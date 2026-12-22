import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/routes/app_navigator.dart';
import '../../../../core/routes/navigation_logger_observer.dart';
import '../../../../core/routes/tab_root_observer.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/widgets/main_nav_bar_widget.dart';
import '../../../notifications/presentation/cubit/unread_notifications_cubit.dart';
import '../../../explore/data/models/explore_filter_model.dart';
import '../widgets/main_shell_scope_widget.dart';
import '../widgets/main_tab_navigator_widget.dart';

/// Stateful shell hosting every in-app screen: one nested [Navigator] per tab,
/// kept alive in an [IndexedStack] so each tab preserves its stack and scroll.
/// Tabs are built lazily on first visit.
class MainShellScreen extends HookWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tabs = MainNavBarWidget.tabRoutes;
    final currentIndex = useState(MainShellScopeWidget.homeTab);
    final exploreRequest = useValueNotifier<ExploreFilterModel?>(null);
    final homeNavVisible = useValueNotifier(true);
    final bookingSheetProgress = useValueNotifier(0.0);
    final isHomeNavVisible = useValueListenable(homeNavVisible);
    final visitedTabs = useRef(<int>{MainShellScopeWidget.homeTab});
    final navigatorKeys = useMemoized(
      () => List.generate(tabs.length, (_) => GlobalKey<NavigatorState>()),
    );
    final observers = useMemoized(
      () => List.generate(tabs.length, (_) => NavigationLoggerObserver()),
    );
    final rootObservers = useMemoized(
      () => List.generate(tabs.length, (_) => TabRootObserver()),
    );
    useEffect(
      () => () {
        for (final observer in rootObservers) {
          observer.dispose();
        }
      },
      const [],
    );
    // A push tapped before sign-in or the app lock opens once the shell shows.
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => AppNavigator.onShellReady(),
      );
      return AppNavigator.onShellClosed;
    }, const []);
    // Figma shows the nav bar only on tab roots; pushed screens go full height.
    final isAtTabRoot = useValueListenable(
      rootObservers[currentIndex.value].isAtRoot,
    );
    final tabFade = useAnimationController(
      duration: AppAnimations.duration(context, AppAnimations.slow),
      initialValue: 1,
    );
    final tabCurve = useMemoized(
      () => CurvedAnimation(parent: tabFade, curve: AppAnimations.standard),
    );
    final tabRise = useMemoized(
      () => Tween<Offset>(
        begin: const Offset(0, AppAnimations.entranceOffset / 2),
        end: Offset.zero,
      ).animate(tabCurve),
    );

    void switchTab(int index) {
      homeNavVisible.value = true;
      if (index == currentIndex.value) {
        navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
        return;
      }
      visitedTabs.value.add(index);
      currentIndex.value = index;
      tabFade.forward(from: 0);
    }

    return BlocProvider<UnreadNotificationsCubit>(
      create: (_) => sl<UnreadNotificationsCubit>()..refresh(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final navigator = navigatorKeys[currentIndex.value].currentState;
          if (navigator != null && navigator.canPop()) {
            navigator.pop();
          } else if (currentIndex.value != MainShellScopeWidget.homeTab) {
            currentIndex.value = MainShellScopeWidget.homeTab;
          } else {
            SystemNavigator.pop();
          }
        },
        child: MainShellScopeWidget(
          onSwitchTab: switchTab,
          exploreRequest: exploreRequest,
          homeNavVisible: homeNavVisible,
          bookingSheetProgress: bookingSheetProgress,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: bookingSheetProgress.value),
            duration: AppAnimations.duration(context, AppAnimations.base),
            curve: AppAnimations.standard,
            builder: (context, progress, child) => Transform.scale(
              scale: AppAnimations.isReduced(context)
                  ? 1
                  : 1 - (0.04 * progress),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child!,
                  if (progress > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: AppAnimations.isReduced(context)
                                ? 0
                                : 10 * progress,
                            sigmaY: AppAnimations.isReduced(context)
                                ? 0
                                : 10 * progress,
                          ),
                          child: ColoredBox(
                            color: AppColors.brandNavy.withValues(
                              alpha: 0.18 * progress,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            child: Scaffold(
              backgroundColor: AppColors.pageBackground,
              // The nav bar floats over the page: content scrolls behind its
              // frosted glass, and lists add its height as bottom padding.
              extendBody: true,
              bottomNavigationBar: isAtTabRoot
                  ? AnimatedSlide(
                      offset:
                          currentIndex.value == MainShellScopeWidget.homeTab &&
                              !isHomeNavVisible &&
                              !AppAnimations.isReduced(context)
                          ? const Offset(0, 1)
                          : Offset.zero,
                      duration: AppAnimations.isReduced(context)
                          ? AppAnimations.reducedMotionFade
                          : AppAnimations.base,
                      curve: AppAnimations.standard,
                      child: AnimatedOpacity(
                        opacity:
                            currentIndex.value !=
                                    MainShellScopeWidget.homeTab ||
                                isHomeNavVisible
                            ? 1
                            : 0,
                        duration: AppAnimations.isReduced(context)
                            ? AppAnimations.reducedMotionFade
                            : AppAnimations.base,
                        curve: AppAnimations.standard,
                        child: IgnorePointer(
                          ignoring:
                              currentIndex.value ==
                                  MainShellScopeWidget.homeTab &&
                              !isHomeNavVisible,
                          child: MainNavBarWidget(
                            currentIndex: currentIndex.value,
                            onTap: switchTab,
                          ),
                        ),
                      ),
                    )
                  : null,
              body: FadeTransition(
                opacity: tabCurve,
                child: SlideTransition(
                  position: tabRise,
                  child: IndexedStack(
                    index: currentIndex.value,
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        if (visitedTabs.value.contains(i))
                          MainTabNavigatorWidget(
                            navigatorKey: navigatorKeys[i],
                            initialRoute: tabs[i],
                            observer: observers[i],
                            rootObserver: rootObservers[i],
                            isActive: i == currentIndex.value,
                          )
                        else
                          const Offstage(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
