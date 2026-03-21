import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/state/auth_bloc.dart';
import '../../features/auth/domain/state/session_bloc.dart';

import '../app_router.gr.dart';

class AuthGuard extends AutoRouteGuard {
  AuthGuard();

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final context = router.navigatorKey.currentContext;
    if (context == null) {
      resolver.redirectUntil(const LoginRoute());
      return;
    }

    final sessionState = context.read<SessionBloc>().state;
    final authState = context.read<AuthBloc>().state;
    final isAuthenticated =
        sessionState is SessionAuthenticated || authState is AuthSuccess;

    if (isAuthenticated) {
      resolver.next(true);
      return;
    }

    resolver.redirectUntil(const LoginRoute());
  }
}
