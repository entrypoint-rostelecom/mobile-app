import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/connectivity/bloc/connectivity_bloc.dart';
import '../../../../core/services/onboarding_service.dart';
import '../../../../router/app_router.gr.dart';
import '../../domain/state/auth_bloc.dart';
import '../../domain/state/session_bloc.dart';

@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _handled = false;

  Future<void> _handleState(SessionState state) async {
    if (_handled) {
      return;
    }

    if (state is SessionUnauthenticated) {
      _handled = true;
      final seen = context.read<OnboardingService>().isSeen();
      if (!mounted) {
        return;
      }
      context.router.replaceAll([
        seen ? const LoginRoute() : const OnboardingRoute(),
      ]);
      return;
    }

    if (state is SessionAuthenticated) {
      _handled = true;
      final isOnline = context.read<ConnectivityBloc>().state.isOnline;
      if (isOnline) {
        context.read<AuthBloc>().add(
          AuthPublicKeySyncRequested(user: state.user),
        );
      }
      context.router.replaceAll([const HomeRoute()]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listener: (context, state) async {
        await _handleState(state);
      },
      child: const Scaffold(
        body: Center(
          child: Image(
            image: AssetImage('assets/logo.png'),
            width: 92,
            height: 92,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
