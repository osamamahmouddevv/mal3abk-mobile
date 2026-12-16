import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'core/app/app_locale.dart';
import 'core/di/service_locator.dart';
import 'core/offline/network_status.dart';
import 'core/routes/app_navigator.dart';
import 'core/routes/app_router.dart';
import 'core/routes/navigation_logger_observer.dart';
import 'core/theme/app_system_ui.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/offline_banner_widget.dart';
import 'core/widgets/maintenance_gate.dart';
import 'features/reference/presentation/cubit/governorates_cubit.dart';

class Mal3abkApp extends StatelessWidget {
  const Mal3abkApp({super.key});

  static final NavigationLoggerObserver _navigationLoggerObserver =
      NavigationLoggerObserver();

  @override
  Widget build(BuildContext context) {
    AppLocale.update(context.locale.languageCode);

    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: AppNavigator.navigatorKey,
        onGenerateTitle: (context) => 'app.name'.tr(context: context),
        theme: AppTheme.light,
        // Leave the initial route to the platform. Android/iOS pass an
        // incoming app/universal link here on a cold start; forcing `/splash`
        // discards the invite before AppRouter can queue it for the shell.
        onGenerateInitialRoutes: AppRouter.onGenerateInitialRoutes,
        onGenerateRoute: AppRouter.onGenerateRoute,
        navigatorObservers: [_navigationLoggerObserver],
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        // Navy heroes override this with AppSystemUi.onDark.
        builder: (context, child) => BlocProvider<GovernoratesCubit>(
          create: (_) => sl<GovernoratesCubit>()..load(),
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppSystemUi.onLight,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: MaintenanceGate(
                child: OfflineBannerWidget(
                  status: sl<NetworkStatus>().state,
                  child: child!,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
