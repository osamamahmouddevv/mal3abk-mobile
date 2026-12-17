import 'dart:async';

import 'package:dio/dio.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../config/env_config.dart';
import '../utils/app_logger.dart';

/// A slot was held, booked or freed on a venue someone is looking at.
class SlotStatusUpdate {
  const SlotStatusUpdate({
    required this.venueId,
    required this.pitchId,
    required this.startUtc,
    required this.endUtc,
    required this.status,
    required this.changedAtUtc,
  });

  /// Reads the hub's `SlotStatusChanged` payload; null when it is malformed.
  static SlotStatusUpdate? fromHub(Object? payload) {
    if (payload is! Map) return null;
    final start = DateTime.tryParse('${payload['startUtc']}');
    final end = DateTime.tryParse('${payload['endUtc']}');
    final changed = DateTime.tryParse('${payload['changedAtUtc']}');
    final pitchId = payload['pitchId'];
    final status = payload['status'];
    if (start == null ||
        end == null ||
        pitchId is! String ||
        status is! String) {
      return null;
    }
    return SlotStatusUpdate(
      venueId: payload['venueId'] is String ? payload['venueId'] as String : '',
      pitchId: pitchId,
      startUtc: start.toUtc(),
      endUtc: end.toUtc(),
      status: status,
      changedAtUtc: (changed ?? DateTime.now()).toUtc(),
    );
  }

  final String venueId;
  final String pitchId;
  final DateTime startUtc;
  final DateTime endUtc;

  /// `free`, `held` or `booked`.
  final String status;
  final DateTime changedAtUtc;

  bool get isFree => status == 'free';

  /// The availability API's slot state for this update: 0 available,
  /// 1 held, 2 booked.
  int get slotState => switch (status) {
    'free' => 0,
    'held' => 1,
    _ => 2,
  };
}

/// One of the signed-in player's bookings changed (approved, rejected, ...).
class BookingStatusUpdate {
  const BookingStatusUpdate({required this.bookingId, required this.status});

  static BookingStatusUpdate? fromHub(Object? payload) {
    if (payload is! Map) return null;
    final id = payload['bookingId'];
    final status = payload['status'];
    if (id is! String || status is! String) return null;
    return BookingStatusUpdate(bookingId: id, status: status);
  }

  final String bookingId;
  final String status;
}

class ChatMessageUpdate {
  const ChatMessageUpdate({
    required this.id,
    required this.roomId,
    required this.senderUserId,
    this.senderName,
    this.isMine = false,
    required this.body,
    required this.createdAtUtc,
    this.isGlobal = false,
    this.teamId,
    this.replyToMessageId,
    this.mentions = const [],
  });

  static ChatMessageUpdate? fromHub(Object? payload) {
    if (payload is! Map) return null;
    final id = payload['id'];
    final roomId = payload['roomId'];
    final senderUserId = payload['senderUserId'];
    final body = payload['body'];
    final createdAt = DateTime.tryParse('${payload['createdAtUtc']}');
    if (id is! String ||
        roomId is! String ||
        senderUserId is! String ||
        body is! String ||
        createdAt == null) {
      return null;
    }
    return ChatMessageUpdate(
      id: id,
      roomId: roomId,
      senderUserId: senderUserId,
      senderName: payload['senderName'] as String?,
      isMine: payload['isMine'] as bool? ?? false,
      body: body,
      createdAtUtc: createdAt.toUtc(),
      isGlobal: payload['isGlobal'] as bool? ?? false,
      teamId: payload['teamId'] is String ? payload['teamId'] as String : null,
      replyToMessageId: payload['replyToMessageId'] is String
          ? payload['replyToMessageId'] as String
          : null,
      mentions: (payload['mentions'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .where((item) => item['targetId'] is String && item['type'] is String)
          .map(
            (item) => ChatMentionUpdate(
              targetId: item['targetId'] as String,
              type: item['type'] as String,
            ),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final String roomId;
  final String senderUserId;
  final String? senderName;
  final bool isMine;
  final String body;
  final DateTime createdAtUtc;
  final bool isGlobal;
  final String? teamId;
  final String? replyToMessageId;
  final List<ChatMentionUpdate> mentions;
}

class ChatReactionUpdate {
  const ChatReactionUpdate({
    required this.messageId,
    required this.roomId,
    required this.userId,
    required this.isGlobal,
    this.teamId,
    this.reaction,
    required this.items,
  });

  static ChatReactionUpdate? fromHub(Object? payload) {
    if (payload is! Map ||
        payload['messageId'] is! String ||
        payload['roomId'] is! String ||
        payload['userId'] is! String) {
      return null;
    }
    final items = (payload['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .where((item) => item['reaction'] is String)
        .map(
          (item) => ChatReactionItemUpdate(
            reaction: item['reaction'] as String,
            count: item['count'] as int? ?? 0,
            reactedByMe: item['reactedByMe'] as bool? ?? false,
          ),
        )
        .toList(growable: false);
    return ChatReactionUpdate(
      messageId: payload['messageId'] as String,
      roomId: payload['roomId'] as String,
      userId: payload['userId'] as String,
      isGlobal: payload['isGlobal'] as bool? ?? false,
      teamId: payload['teamId'] as String?,
      reaction: payload['reaction'] as String?,
      items: items,
    );
  }

  final String messageId;
  final String roomId;
  final String userId;
  final bool isGlobal;
  final String? teamId;
  final String? reaction;
  final List<ChatReactionItemUpdate> items;
}

class ChatReactionItemUpdate {
  const ChatReactionItemUpdate({
    required this.reaction,
    required this.count,
    required this.reactedByMe,
  });

  final String reaction;
  final int count;
  final bool reactedByMe;
}

class ChatTypingUpdate {
  const ChatTypingUpdate({
    required this.roomId,
    required this.userId,
    required this.displayName,
    required this.isTyping,
    required this.isGlobal,
    this.teamId,
  });

  static ChatTypingUpdate? fromHub(Object? payload) {
    if (payload is! Map ||
        payload['roomId'] is! String ||
        payload['userId'] is! String ||
        payload['displayName'] is! String) {
      return null;
    }
    return ChatTypingUpdate(
      roomId: payload['roomId'] as String,
      userId: payload['userId'] as String,
      displayName: payload['displayName'] as String,
      isTyping: payload['isTyping'] as bool? ?? false,
      isGlobal: payload['isGlobal'] as bool? ?? false,
      teamId: payload['teamId'] as String?,
    );
  }

  final String roomId;
  final String userId;
  final String displayName;
  final bool isTyping;
  final bool isGlobal;
  final String? teamId;
}

class ChatPresenceUpdate {
  const ChatPresenceUpdate({
    required this.roomId,
    required this.userId,
    required this.teamId,
    required this.isOnline,
  });

  static ChatPresenceUpdate? fromHub(Object? payload) {
    if (payload is! Map ||
        payload['roomId'] is! String ||
        payload['userId'] is! String ||
        payload['teamId'] is! String) {
      return null;
    }
    return ChatPresenceUpdate(
      roomId: payload['roomId'] as String,
      userId: payload['userId'] as String,
      teamId: payload['teamId'] as String,
      isOnline: payload['isOnline'] as bool? ?? false,
    );
  }

  final String roomId;
  final String userId;
  final String teamId;
  final bool isOnline;
}

class ChatMentionUpdate {
  const ChatMentionUpdate({required this.targetId, required this.type});

  final String targetId;
  final String type;
}

class ChatMessageDeletedUpdate {
  const ChatMessageDeletedUpdate({
    required this.roomId,
    required this.messageId,
    required this.actorUserId,
  });

  static ChatMessageDeletedUpdate? fromHub(Object? payload) {
    if (payload is! Map) return null;
    final roomId = payload['roomId'];
    final messageId = payload['messageId'];
    final actorUserId = payload['actorUserId'];
    if (roomId is! String || messageId is! String || actorUserId is! String) {
      return null;
    }
    return ChatMessageDeletedUpdate(
      roomId: roomId,
      messageId: messageId,
      actorUserId: actorUserId,
    );
  }

  final String roomId;
  final String messageId;
  final String actorUserId;
}

class ChatUserBannedUpdate {
  const ChatUserBannedUpdate({required this.userId, this.roomId});

  static ChatUserBannedUpdate? fromHub(Object? payload) {
    if (payload is! Map || payload['userId'] is! String) return null;
    return ChatUserBannedUpdate(
      userId: payload['userId'] as String,
      roomId: payload['roomId'] is String ? payload['roomId'] as String : null,
    );
  }

  final String userId;
  final String? roomId;
}

class ChatRoomReadUpdate {
  const ChatRoomReadUpdate({
    required this.roomId,
    required this.isGlobal,
    required this.readerUserId,
    required this.readAtUtc,
    this.teamId,
  });

  static ChatRoomReadUpdate? fromHub(Object? payload) {
    if (payload is! Map) return null;
    final roomId = payload['roomId'];
    final readerUserId = payload['readerUserId'];
    final readAt = DateTime.tryParse('${payload['readAtUtc']}');
    if (roomId is! String || readerUserId is! String || readAt == null) {
      return null;
    }
    return ChatRoomReadUpdate(
      roomId: roomId,
      isGlobal: payload['isGlobal'] as bool? ?? false,
      teamId: payload['teamId'] is String ? payload['teamId'] as String : null,
      readerUserId: readerUserId,
      readAtUtc: readAt.toUtc(),
    );
  }

  final String roomId;
  final bool isGlobal;
  final String? teamId;
  final String readerUserId;
  final DateTime readAtUtc;
}

/// Live booking updates from the API's `/hubs/booking` (SignalR over
/// WebSockets only).
abstract class RealtimeService {
  /// Slots changing on the venue days being watched.
  Stream<SlotStatusUpdate> get slotUpdates;

  /// The signed-in player's own bookings changing.
  Stream<BookingStatusUpdate> get bookingUpdates;

  Stream<ChatMessageUpdate> get chatMessageUpdates => const Stream.empty();
  Stream<ChatMessageDeletedUpdate> get chatMessageDeletedUpdates =>
      const Stream.empty();
  Stream<ChatUserBannedUpdate> get chatUserBannedUpdates =>
      const Stream.empty();
  Stream<ChatReactionUpdate> get chatReactionUpdates => const Stream.empty();
  Stream<ChatTypingUpdate> get chatTypingUpdates => const Stream.empty();
  Stream<ChatPresenceUpdate> get chatPresenceUpdates => const Stream.empty();
  Stream<ChatRoomReadUpdate> get chatRoomReadUpdates => const Stream.empty();

  /// Fires after a dropped connection is back: updates sent meanwhile were
  /// missed, so screens reload what they show.
  Stream<void> get reconnected;

  /// Follows one venue's business day (`YYYY-MM-DD`, Cairo). Connects when
  /// needed; a guest without a session gets no live updates.
  Future<void> watchVenue(String venueId, String date);

  Future<void> leaveVenue(String venueId, String date);

  /// Opens the connection without watching a venue, for the player's own
  /// booking updates. Does nothing when already connected.
  Future<void> connect();

  /// Signs the connection out (sign-out): the next watch opens a new one
  /// for whoever is signed in then.
  Future<void> disconnect();

  Future<void> joinGlobalChat() async {}
  Future<void> joinTeamChat(String teamId) async {}
  Future<void> leaveTeamChat(String roomId) async {}
  Future<void> sendGlobalTyping(bool isTyping) async {}
  Future<void> sendTeamTyping(String teamId, bool isTyping) async {}
}

/// [RealtimeService] on SignalR. Every connection, reconnections included,
/// opens with a fresh single-use ticket from `POST /realtime/ticket`, so the
/// negotiate step is skipped: it would spend the ticket before the socket.
class SignalRRealtimeService implements RealtimeService {
  SignalRRealtimeService({required this.dio, required this.envConfig});

  /// The app's authenticated client, used only to get tickets.
  final Dio dio;
  final EnvConfig envConfig;

  static const String hubPath = '/hubs/booking';
  static const String chatHubPath = '/hubs/chat';
  static const String ticketPath = '/api/v1/realtime/ticket';

  final _slots = StreamController<SlotStatusUpdate>.broadcast();
  final _bookings = StreamController<BookingStatusUpdate>.broadcast();
  final _chatMessages = StreamController<ChatMessageUpdate>.broadcast();
  final _chatDeleted = StreamController<ChatMessageDeletedUpdate>.broadcast();
  final _chatBanned = StreamController<ChatUserBannedUpdate>.broadcast();
  final _chatReactions = StreamController<ChatReactionUpdate>.broadcast();
  final _chatTyping = StreamController<ChatTypingUpdate>.broadcast();
  final _chatPresence = StreamController<ChatPresenceUpdate>.broadcast();
  final _chatRoomReads = StreamController<ChatRoomReadUpdate>.broadcast();
  final _reconnected = StreamController<void>.broadcast();

  /// Venue days being watched, re-joined after every reconnect.
  final Set<(String, String)> _watched = {};
  final Set<String> _watchedTeams = {};
  final Set<(String, String)> _watchedDirectTeams = {};
  bool _watchingGlobalChat = false;

  HubConnection? _connection;
  Future<HubConnection?>? _connecting;
  HubConnection? _chatConnection;
  Future<HubConnection?>? _chatConnecting;

  @override
  Stream<SlotStatusUpdate> get slotUpdates => _slots.stream;

  @override
  Stream<BookingStatusUpdate> get bookingUpdates => _bookings.stream;

  @override
  Stream<ChatMessageUpdate> get chatMessageUpdates => _chatMessages.stream;

  @override
  Stream<ChatMessageDeletedUpdate> get chatMessageDeletedUpdates =>
      _chatDeleted.stream;

  @override
  Stream<ChatUserBannedUpdate> get chatUserBannedUpdates => _chatBanned.stream;
  @override
  Stream<ChatReactionUpdate> get chatReactionUpdates => _chatReactions.stream;
  @override
  Stream<ChatTypingUpdate> get chatTypingUpdates => _chatTyping.stream;
  @override
  Stream<ChatPresenceUpdate> get chatPresenceUpdates => _chatPresence.stream;

  @override
  Stream<ChatRoomReadUpdate> get chatRoomReadUpdates => _chatRoomReads.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  Future<void> watchVenue(String venueId, String date) async {
    _watched.add((venueId, date));
    final connection = await _ensureConnected();
    if (connection == null) return;
    try {
      await connection.invoke('WatchVenue', args: [venueId, date]);
    } on Exception catch (e) {
      AppLogger.w('Live slots unavailable: ${e.runtimeType}');
    }
  }

  @override
  Future<void> leaveVenue(String venueId, String date) async {
    _watched.remove((venueId, date));
    final connection = _connection;
    if (connection?.state != HubConnectionState.Connected) return;
    try {
      await connection!.invoke('LeaveVenue', args: [venueId, date]);
    } on Exception {
      // The room is dropped with the connection anyway.
    }
  }

  @override
  Future<void> connect() => _ensureConnected();

  @override
  Future<void> disconnect() async {
    _watched.clear();
    _watchedTeams.clear();
    _watchedDirectTeams.clear();
    _watchingGlobalChat = false;
    final connection = _connection;
    _connection = null;
    _connecting = null;
    final chatConnection = _chatConnection;
    _chatConnection = null;
    _chatConnecting = null;
    try {
      await connection?.stop();
      await chatConnection?.stop();
    } on Exception {
      // Already closed.
    }
  }

  @override
  Future<void> joinGlobalChat() async {
    _watchingGlobalChat = true;
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke('JoinGlobalRoom');
    } on Exception catch (e) {
      AppLogger.w('Live global chat unavailable: ${e.runtimeType}');
    }
  }

  @override
  Future<void> joinTeamChat(String teamId) async {
    _watchedTeams.add(teamId);
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke('JoinTeamRoom', args: [teamId]);
    } on Exception catch (e) {
      AppLogger.w('Live team chat unavailable: ${e.runtimeType}');
    }
  }

  @override
  Future<void> leaveTeamChat(String teamId) async {
    _watchedTeams.remove(teamId);
    final connection = _chatConnection;
    if (connection?.state != HubConnectionState.Connected) return;
    try {
      await connection!.invoke('LeaveTeamRoom', args: [teamId]);
    } on Exception {
      // The room is dropped with the connection anyway.
    }
  }

  Future<void> joinTeamDirectChat(String teamId, String otherTeamId) async {
    _watchedDirectTeams.add((teamId, otherTeamId));
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke(
        'JoinTeamDirectRoom',
        args: [teamId, otherTeamId],
      );
    } on Exception catch (e) {
      AppLogger.w('Live direct team chat unavailable: ${e.runtimeType}');
    }
  }

  Future<void> leaveTeamDirectChat(String teamId, String otherTeamId) async {
    _watchedDirectTeams.remove((teamId, otherTeamId));
    final connection = _chatConnection;
    if (connection?.state != HubConnectionState.Connected) return;
    try {
      await connection!.invoke(
        'LeaveTeamDirectRoom',
        args: [teamId, otherTeamId],
      );
    } on Exception {
      // The room is dropped with the connection anyway.
    }
  }

  @override
  Future<void> sendGlobalTyping(bool isTyping) async {
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke('SendGlobalTyping', args: [isTyping]);
    } on Exception {
      // The connection may already be gone; the next send will reconnect.
    }
  }

  @override
  Future<void> sendTeamTyping(String teamId, bool isTyping) async {
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke('SendTeamTyping', args: [teamId, isTyping]);
    } on Exception {
      // The connection may already be gone; the next send will reconnect.
    }
  }

  Future<void> sendTeamDirectTyping(
    String teamId,
    String otherTeamId,
    bool isTyping,
  ) async {
    final connection = await _ensureChatConnected();
    if (connection == null) return;
    try {
      await connection.invoke(
        'SendTeamDirectTyping',
        args: [teamId, otherTeamId, isTyping],
      );
    } on Exception {
      // The connection may already be gone; the next send will reconnect.
    }
  }

  Future<HubConnection?> _ensureConnected() {
    final current = _connection;
    if (current != null && current.state == HubConnectionState.Connected) {
      return Future.value(current);
    }
    return _connecting ??= _connect().whenComplete(() => _connecting = null);
  }

  Future<HubConnection?> _connect() async {
    final previous = _connection;
    if (previous != null) {
      try {
        await previous.stop();
      } on Exception {
        // Replaced below.
      }
    }

    final connection =
        HubConnectionBuilder()
            .withUrl(
              '${envConfig.baseUrl}$hubPath',
              options: HttpConnectionOptions(
                transport: HttpTransportType.WebSockets,
                skipNegotiation: true,
                accessTokenFactory: _ticket,
                requestTimeout: 15000,
              ),
            )
            .withAutomaticReconnect(
              retryDelays: [0, 2000, 5000, 10000, 20000, 30000],
            )
            .build()
          // Quiet sockets are kept open through proxies (SECURITY.md: 15-30 s).
          ..keepAliveIntervalInMilliseconds = 15000
          ..serverTimeoutInMilliseconds = 40000;

    connection.on('SlotStatusChanged', (args) {
      final update = SlotStatusUpdate.fromHub(args?.firstOrNull);
      if (update != null) _slots.add(update);
    });
    connection.on('BookingUpdated', (args) {
      final update = BookingStatusUpdate.fromHub(args?.firstOrNull);
      if (update != null) _bookings.add(update);
    });
    connection.onreconnected(({connectionId}) async {
      // A new connection has no rooms: join them again, then let screens
      // catch up on what changed while it was down.
      for (final (venueId, date) in _watched.toList()) {
        try {
          await connection.invoke('WatchVenue', args: [venueId, date]);
        } on Exception {
          // Retried on the next reconnect.
        }
      }
      _reconnected.add(null);
    });

    try {
      await connection.start();
      _connection = connection;
      return connection;
    } on Exception catch (e) {
      // Signed out, offline or the hub is down: the screens still work,
      // only without live updates.
      AppLogger.w('Realtime connection failed: ${e.runtimeType}');
      return null;
    }
  }

  Future<HubConnection?> _ensureChatConnected() {
    final current = _chatConnection;
    if (current != null && current.state == HubConnectionState.Connected) {
      return Future.value(current);
    }
    return _chatConnecting ??= _connectChat().whenComplete(
      () => _chatConnecting = null,
    );
  }

  Future<HubConnection?> _connectChat() async {
    final previous = _chatConnection;
    if (previous != null) {
      try {
        await previous.stop();
      } on Exception {
        /* Replaced below. */
      }
    }
    final connection =
        HubConnectionBuilder()
            .withUrl(
              '${envConfig.baseUrl}$chatHubPath',
              options: HttpConnectionOptions(
                transport: HttpTransportType.WebSockets,
                skipNegotiation: true,
                accessTokenFactory: _ticket,
                requestTimeout: 15000,
              ),
            )
            .withAutomaticReconnect(
              retryDelays: [0, 2000, 5000, 10000, 20000, 30000],
            )
            .build()
          ..keepAliveIntervalInMilliseconds = 15000
          ..serverTimeoutInMilliseconds = 40000;

    connection.on('ChatMessageCreated', (args) {
      final update = ChatMessageUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatMessages.add(update);
    });
    connection.on('ChatMessageDeleted', (args) {
      final update = ChatMessageDeletedUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatDeleted.add(update);
    });
    connection.on('ChatUserBanned', (args) {
      final update = ChatUserBannedUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatBanned.add(update);
    });
    connection.on('ChatReactionUpdated', (args) {
      final update = ChatReactionUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatReactions.add(update);
    });
    connection.on('ChatTyping', (args) {
      final update = ChatTypingUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatTyping.add(update);
    });
    connection.on('ChatPresenceChanged', (args) {
      final update = ChatPresenceUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatPresence.add(update);
    });
    connection.on('ChatRoomRead', (args) {
      final update = ChatRoomReadUpdate.fromHub(args?.firstOrNull);
      if (update != null) _chatRoomReads.add(update);
    });
    connection.on('ChatPresenceSnapshot', (args) {
      final payload = args?.firstOrNull;
      if (payload is! List) return;
      for (final item in payload) {
        final update = ChatPresenceUpdate.fromHub(item);
        if (update != null) _chatPresence.add(update);
      }
    });
    connection.onreconnected(({connectionId}) async {
      if (_watchingGlobalChat) {
        try {
          await connection.invoke('JoinGlobalRoom');
        } on Exception {
          /* Retried on reconnect. */
        }
      }
      for (final teamId in _watchedTeams.toList()) {
        try {
          await connection.invoke('JoinTeamRoom', args: [teamId]);
        } on Exception {
          /* Retried on reconnect. */
        }
      }
      for (final (teamId, otherTeamId) in _watchedDirectTeams.toList()) {
        try {
          await connection.invoke(
            'JoinTeamDirectRoom',
            args: [teamId, otherTeamId],
          );
        } on Exception {
          /* Retried on reconnect. */
        }
      }
      _reconnected.add(null);
    });
    try {
      await connection.start();
      _chatConnection = connection;
      return connection;
    } on Exception catch (e) {
      AppLogger.w('Chat realtime connection failed: ${e.runtimeType}');
      return null;
    }
  }

  Future<String> _ticket() async {
    final response = await dio.post<Map<String, dynamic>>(ticketPath);
    final ticket = response.data?['ticket'];
    if (ticket is! String || ticket.isEmpty) {
      throw StateError('No realtime ticket');
    }
    return ticket;
  }
}

extension DirectChatRealtime on RealtimeService {
  Future<void> joinTeamDirectChat(String teamId, String otherTeamId) {
    final service = this;
    if (service is SignalRRealtimeService) {
      return service.joinTeamDirectChat(teamId, otherTeamId);
    }
    return Future.value();
  }

  Future<void> leaveTeamDirectChat(String teamId, String otherTeamId) {
    final service = this;
    if (service is SignalRRealtimeService) {
      return service.leaveTeamDirectChat(teamId, otherTeamId);
    }
    return Future.value();
  }

  Future<void> sendTeamDirectTyping(
    String teamId,
    String otherTeamId,
    bool isTyping,
  ) {
    final service = this;
    if (service is SignalRRealtimeService) {
      return service.sendTeamDirectTyping(teamId, otherTeamId, isTyping);
    }
    return Future.value();
  }
}
