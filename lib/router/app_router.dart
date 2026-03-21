import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'app_router.gr.dart';
import 'guards/auth_guard.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
late final AppRouter appRouter;

@AutoRouterConfig(generateForDir: ['lib'], replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter() : authGuard = AuthGuard();

  final AuthGuard authGuard;

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: OnboardingRoute.page, path: '/onboarding'),
    AutoRoute(page: LoginRoute.page, path: '/login'),
    AutoRoute(
      page: HomeRoute.page,
      guards: [authGuard],
      path: '/home',
      children: [
        AutoRoute(page: QrPassRoute.page, path: 'pass', initial: true),
        AutoRoute(page: SettingsRoute.page, path: 'settings'),
      ],
    ),
  ];
}
