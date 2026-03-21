import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/localization/dictionary_helper.dart';
import '../../../../features/connectivity/bloc/connectivity_bloc.dart';
import '../../../../router/app_router.gr.dart';
import '../../../../uikit/banner/offline_banner.dart';
import '../../../../uikit/buttons/color_buttons/primary_button.dart';
import '../../../../uikit/inputs/custom_text_field.dart';
import '../../domain/state/auth_bloc.dart';
import '../../domain/state/session_bloc.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppColorsExt.bg1,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: BlocBuilder<ConnectivityBloc, ConnectivityState>(
            builder: (context, connectivityState) {
              return Column(
                children: [
                  if (!connectivityState.isOnline) const OfflineBanner(),
                  Expanded(
                    child: BlocListener<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is AuthSuccess) {
                          context.read<AuthBloc>().add(
                            AuthPublicKeySyncRequested(user: state.user),
                          );
                          context.read<SessionBloc>().add(SessionRefreshed());
                          context.router.replaceAll([const HomeRoute()]);
                        }

                        if (state is AuthFailure) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.error.message)),
                          );
                        }
                      },
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final bottomInset = MediaQuery.of(
                            context,
                          ).viewInsets.bottom;

                          return SingleChildScrollView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: EdgeInsets.only(bottom: bottomInset + 20),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _TopHeader(compact: keyboardVisible),
                                    const SizedBox(height: 24),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: BlocBuilder<AuthBloc, AuthState>(
                                        builder: (context, state) {
                                          final loginEmpty = _loginController
                                              .text
                                              .trim()
                                              .isEmpty;
                                          final passwordEmpty =
                                              _passwordController.text
                                                  .trim()
                                                  .isEmpty;

                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                context.tl('login_title'),
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.displayLarge,
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                context.tl('login_subtitle'),
                                                style: TextStyles.text.copyWith(
                                                  color: AppColorsExt.fill2,
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              CustomTextField(
                                                controller: _loginController,
                                                label: context.tl('login'),
                                                showClearButton: true,
                                                onChanged: (_) =>
                                                    setState(() {}),
                                              ),
                                              const SizedBox(height: 12),
                                              CustomTextField(
                                                controller: _passwordController,
                                                label: context.tl('password'),
                                                showEyeButton: true,
                                                onChanged: (_) =>
                                                    setState(() {}),
                                              ),
                                              const SizedBox(height: 20),
                                              PrimaryButton(
                                                disabled:
                                                    loginEmpty || passwordEmpty,
                                                isLoading: state is AuthLoading,
                                                onTap: () {
                                                  context.read<AuthBloc>().add(
                                                    AuthLoginRequested(
                                                      login: _loginController
                                                          .text
                                                          .trim(),
                                                      password:
                                                          _passwordController
                                                              .text,
                                                    ),
                                                  );
                                                },
                                                text: context.tl('enter'),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    const Spacer(),
                                    AnimatedOpacity(
                                      opacity: keyboardVisible ? 0 : 1,
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      child: IgnorePointer(
                                        ignoring: keyboardVisible,
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            8,
                                            16,
                                            20,
                                          ),
                                          child: Text(
                                            context.tl('login_footer_secure'),
                                            textAlign: TextAlign.center,
                                            style: TextStyles.textSmall
                                                .copyWith(
                                                  color: AppColorsExt.fill3,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 120.0 : 200.0;
    final logoWidth = compact ? 120.0 : 180.0;
    final logoHeight = compact ? 48.0 : 64.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.fastOutSlowIn,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColorsExt.primary,
            AppColorsExt.primary.withValues(alpha: 0.8),
            AppColorsExt.primary.withValues(alpha: 0.95),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorsExt.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background abstract shape (Rostelecom slanted style)
          Positioned(
            right: -20,
            bottom: -20,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: compact ? 100 : 160,
              transform: Matrix4.rotationZ(-0.2),

              height: compact ? 100 : 160,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),
          Positioned(
            left: -30,
            top: -10,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: compact ? 80 : 120,
              height: compact ? 80 : 120,
              transform: Matrix4.rotationZ(0.5),

              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          // Logo container
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.fastOutSlowIn,
              width: logoWidth,
              height: logoHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 16.0 : 24.0,
                vertical: compact ? 8.0 : 12.0,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Image.asset(
                  AppAssets.horizontalLogoForLocale(
                    Localizations.localeOf(context),
                  ),
                  key: ValueKey(compact),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
