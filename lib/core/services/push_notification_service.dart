import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/notifications/data/apis/notifications_api_service.dart';
import '../local_storage/auth_token_storage.dart';
import '../local_storage/secure_storage.dart';
import '../routes/app_navigator.dart';
import '../routes/deep_link_resolver.dart';
import '../utils/app_logger.dart';
import '../widgets/app_top_snack_bar.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Already initialized or platform default
  }
}

class PushNotificationService {
  PushNotificationService({
    required this.notificationsApiService,
    required this.tokenStorage,
  });

  final NotificationsApiService notificationsApiService;
  final AuthTokenStorage tokenStorage;

  static const String permissionAskedKey = 'push_permission_asked';
  static const String _channelId = 'malabak_push';
  static const String _channelName = 'إشعارات ملعبك';
  static const String _channelDescription = 'إشعارات ملعبك المهمة';

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static bool _localNotificationsInitialized = false;

  bool _initialized = false;
  String? _lastRegisteredToken;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // No permission prompt at launch: it is asked in context, on the
      // onboarding notifications step or once the signed-in shell shows.
      AppNavigator.shellShown.addListener(_askWhenShellShows);

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );

      try {
        await _initializeLocalNotifications();
      } catch (error) {
        // FCM reception and the unread badge must keep working even if the
        // native local-notification plugin is unavailable on a platform.
        AppLogger.w('Local notification setup failed: ${error.runtimeType}');
      }

      // Android shows no FCM system notification while the app is open, so
      // the app shows a local notification and refreshes the bell.
      FirebaseMessaging.onMessage.listen(showForegroundPush);

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        AppLogger.d('App opened from a push');
        openFromPush(message.data);
      });

      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        AppLogger.d('App launched from a push');
        openFromPush(initialMessage.data);
      }

      FirebaseMessaging.instance.onRegistered.listen((newToken) {
        _lastRegisteredToken = null;
        syncPushToken(forcedToken: newToken);
      });

      await syncPushToken();
    } catch (e) {
      AppLogger.w('Push setup failed: ${e.runtimeType}');
    }
  }

  void _askWhenShellShows() {
    if (AppNavigator.shellShown.value) {
      unawaited(requestPermissionIfNeverAsked());
    }
  }

  /// Shows the system prompt (Android 13+ / iOS) and registers the push
  /// token when allowed. True when notifications may be shown.
  Future<bool> requestPermission() async {
    try {
      await SharedPrefHelper.setData(permissionAskedKey, true);
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final status = settings.authorizationStatus;
      AppLogger.d('FCM permission: ${status.name}');
      final granted =
          status == AuthorizationStatus.authorized ||
          status == AuthorizationStatus.provisional;
      if (granted) await syncPushToken();
      return granted;
    } catch (e) {
      AppLogger.w('Push permission request failed: ${e.runtimeType}');
      return false;
    }
  }

  /// The player chose "not now": don't ask again on their own.
  Future<void> declinePermission() async {
    try {
      await SharedPrefHelper.setData(permissionAskedKey, true);
    } catch (_) {
      // Worst case they are asked once more.
    }
  }

  /// Players who skipped onboarding (an existing account on a new phone)
  /// are asked once, when the shell first shows.
  Future<void> requestPermissionIfNeverAsked() async {
    try {
      if (await SharedPrefHelper.getBool(permissionAskedKey)) return;
    } catch (_) {
      return;
    }
    await requestPermission();
  }

  /// Fires once per push that arrives while the app is open, so unread
  /// badges can refresh.
  static Stream<void> get received => _received.stream;
  static final StreamController<void> _received =
      StreamController<void>.broadcast();

  static Future<void> _initializeLocalNotifications() async {
    if (_localNotificationsInitialized) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final data = jsonDecode(payload);
          if (data is Map) {
            openFromPush(Map<String, dynamic>.from(data));
          }
        } catch (error) {
          AppLogger.w(
            'Local notification payload ignored: ${error.runtimeType}',
          );
        }
      },
    );

    final android = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      ),
    );
    _localNotificationsInitialized = true;
  }

  /// Shows a push that arrived while the app is open as a system notification
  /// on Android and refreshes the in-app unread badge.
  static Future<void> showForegroundPush(RemoteMessage message) async {
    AppLogger.d('Foreground push received');
    _received.add(null);

    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();

    if (Platform.isAndroid) {
      if (title == null || title.isEmpty || body == null || body.isEmpty) {
        return;
      }
      try {
        await _initializeLocalNotifications();
        await _localNotifications.show(
          id: _notificationId(message),
          title: title,
          body: body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              icon: 'ic_notification',
              importance: Importance.high,
              priority: Priority.high,
              playSound: true,
            ),
          ),
          payload: jsonEncode(message.data),
        );
      } catch (error) {
        AppLogger.w(
          'Foreground local notification failed: ${error.runtimeType}',
        );
      }
      return;
    }

    // iOS uses FCM's foreground presentation options configured above.
    final context = AppNavigator.navigatorKey.currentContext;
    if (title == null || title.isEmpty || context == null) return;
    final hasLink = DeepLinkResolver.resolve(_linkOf(message.data)) != null;
    AppTopSnackBar.showInfo(
      context,
      title,
      actionLabel: hasLink ? 'notifications.view'.tr(context: context) : null,
      onAction: hasLink ? () => openFromPush(message.data) : null,
    );
  }

  static int _notificationId(RemoteMessage message) {
    final source =
        message.messageId ?? DateTime.now().microsecondsSinceEpoch.toString();
    return source.hashCode.abs();
  }

  static String? _linkOf(Map<String, dynamic> data) {
    final link = data['deepLink'] ?? data['deep_link'] ?? data['link'];
    return link is String ? link : null;
  }

  /// Opens the screen a tapped push points to. The link is checked by
  /// [DeepLinkResolver]: unknown or foreign links open nothing.
  static void openFromPush(Map<String, dynamic> data) {
    final target = DeepLinkResolver.resolve(_linkOf(data));
    if (target != null) AppNavigator.openDeepLink(target);
  }

  Future<void> syncPushToken({String? forcedToken}) async {
    try {
      final hasSession = await tokenStorage.hasSession();
      if (!hasSession) return;

      var token = forcedToken;
      if (token == null || token.isEmpty) {
        // ignore: deprecated_member_use
        token = await FirebaseMessaging.instance.getToken();
      }
      if (token == null || token.isEmpty || token == _lastRegisteredToken) {
        return;
      }

      // The API's DevicePlatform enum is sent as its number:
      // Android = 0, Ios = 1, Web = 2. A name is rejected with 400.
      final platform = Platform.isAndroid ? 0 : (Platform.isIOS ? 1 : 2);
      await notificationsApiService.registerPushToken({
        'token': token,
        'platform': platform,
      });
      _lastRegisteredToken = token;
      AppLogger.d('Push token registered');
    } catch (e) {
      AppLogger.w('Push token registration failed: ${e.runtimeType}');
    }
  }

  Future<void> unregisterPushToken() async {
    try {
      final token =
          _lastRegisteredToken ??
          // ignore: deprecated_member_use
          await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await notificationsApiService.unregisterPushToken({'token': token});
        // ignore: deprecated_member_use
        await FirebaseMessaging.instance.deleteToken();
      }
      _lastRegisteredToken = null;
      AppLogger.d('Push token unregistered');
    } catch (e) {
      AppLogger.w('Push token unregistration failed: ${e.runtimeType}');
    }
  }
}
