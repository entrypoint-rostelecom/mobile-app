import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/constants/rt_design_tokens.dart';
import '../../../../core/errors/app_errors.dart';
import '../../../../core/localization/dictionary_helper.dart';
import '../../../../core/services/device_time_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../router/app_router.gr.dart';
import '../../../auth/domain/state/session_bloc.dart';
import '../../../connectivity/bloc/connectivity_bloc.dart';
import '../../domain/state/qr_bloc.dart';

@RoutePage()
class QrPassPage extends StatefulWidget {
  const QrPassPage({super.key});

  @override
  State<QrPassPage> createState() => _QrPassPageState();
}

class _QrPassPageState extends State<QrPassPage> with WidgetsBindingObserver {
  static const _qrTtl = 300;
  Brightness? _lastBrightness;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final state = context.read<QrBloc>().state;
      if (state is! QrLoaded && state is! QrLoading) {
        context.read<QrBloc>().add(QrGenerateRequested());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) {
      return;
    }
    if (state == AppLifecycleState.resumed) {
      context.read<QrBloc>().add(QrLifecycleResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    if (_lastBrightness == null) {
      _lastBrightness = brightness;
    } else if (_lastBrightness != brightness) {
      _lastBrightness = brightness;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final state = context.read<QrBloc>().state;
        if (state is QrLoading) {
          return;
        }
        context.read<QrBloc>().add(QrGenerateRequested());
      });
    }

    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    final session = context.watch<SessionBloc>().state;
    final userName = session is SessionAuthenticated
        ? session.user.login
        : 'admin';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              screenTheme.qrGradientStart,
              screenTheme.qrGradientMid,
              screenTheme.qrGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              RTSpace.s6,
              RTSpace.s3,
              RTSpace.s6,
              RTSpace.s6,
            ),
            child: Column(
              children: [
                _TopPassBar(
                  title: context.tl('my_pass_title'),
                  onSettingsTap: () {
                    context.router.push(const SettingsRoute());
                  },
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: MultiBlocListener(
                    listeners: [
                      BlocListener<QrBloc, QrState>(
                        listenWhen: (previous, current) => current is QrFailure,
                        listener: (context, state) {
                          if (state is QrFailure) {
                            if (state.error is DeviceAutoTimeDisabledError) {
                              return;
                            }
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(state.message)),
                              );
                          }
                        },
                      ),
                      BlocListener<QrBloc, QrState>(
                        listenWhen: (previous, current) => current is QrExpired,
                        listener: (context, state) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(content: Text(context.tl('qr_expired'))),
                            );
                          final qrState = context.read<QrBloc>().state;
                          if (qrState is! QrLoading) {
                            context.read<QrBloc>().add(QrGenerateRequested());
                          }
                        },
                      ),
                    ],
                    child: BlocBuilder<ConnectivityBloc, ConnectivityState>(
                      builder: (context, connectivityState) {
                        final isOffline =
                            connectivityState is ConnectivityOffline;
                        return BlocBuilder<QrBloc, QrState>(
                          builder: (context, state) {
                            final failure = state is QrFailure ? state : null;
                            final showAutoTimeScreen =
                                failure?.error is DeviceAutoTimeDisabledError;

                            if (showAutoTimeScreen) {
                              return _AutoTimeDisabledCard(
                                onOpenSettings: () async {
                                  final opened = await context
                                      .read<DeviceTimeService>()
                                      .openDateTimeSettings();
                                  if (!opened || !context.mounted) {
                                    return;
                                  }
                                  context.read<QrBloc>().add(
                                    QrGenerateRequested(),
                                  );
                                },
                              );
                            }

                            final secondsLeft = switch (state) {
                              QrLoaded(:final secondsLeft) => secondsLeft,
                              QrExpired() => 0,
                              _ => 0,
                            };
                            final payload = switch (state) {
                              QrLoaded(:final qr) => qr.payload,
                              _ => '',
                            };
                            final timeText = _formatSeconds(secondsLeft);
                            final progress = (secondsLeft / _qrTtl).clamp(
                              0.0,
                              1.0,
                            );

                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  _PassCard(
                                    isOffline: isOffline,
                                    userName: userName,
                                    expiresText: timeText,
                                    progress: progress,
                                    qrPayload: payload,
                                    screenTheme: screenTheme,
                                  ),
                                  const SizedBox(height: 24),
                                  _RefreshButton(
                                    label: context.tl('refresh_qr'),
                                    isLoading: state is QrLoading,
                                    isDisabled: false,
                                    onTap: () => context.read<QrBloc>().add(
                                      QrGenerateRequested(),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    context.tl('scanner_hint'),
                                    textAlign: TextAlign.center,
                                    style: TextStyles.text.copyWith(
                                      color: AppColorsExt.white.withValues(
                                        alpha: 0.82,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatSeconds(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final minutes = (safe ~/ 60).toString();
    final sec = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$sec';
  }
}

class _TopPassBar extends StatelessWidget {
  const _TopPassBar({required this.title, required this.onSettingsTap});

  final String title;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: screenTheme.settingsTile,
            borderRadius: BorderRadius.circular(RTRadius.xl),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: RTSpace.s1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorsExt.white,
                    borderRadius: BorderRadius.circular(RTRadius.xl),
                  ),
                  child: Image.asset(
                    AppAssets.horizontalLogoForLocale(
                      Localizations.localeOf(context),
                    ),
                    width: 100,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: IconButton(
                  onPressed: onSettingsTap,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    shape: const CircleBorder(),
                    foregroundColor: screenTheme.settingsTextPrimary,
                  ),
                  icon: const Icon(Icons.settings_outlined, size: 28),
                ),
              ),
            ],
          ),
        ),
        IgnorePointer(
          child: Text(
            title,
            style: TextStyles.h4.copyWith(
              color: screenTheme.settingsTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PassCard extends StatelessWidget {
  const _PassCard({
    required this.isOffline,
    required this.userName,
    required this.expiresText,
    required this.progress,
    required this.qrPayload,
    required this.screenTheme,
  });

  final bool isOffline;
  final String userName;
  final String expiresText;
  final double progress;
  final String qrPayload;
  final AppScreenTheme screenTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(RTSpace.s6),
      decoration: BoxDecoration(
        color: screenTheme.settingsTile,
        borderRadius: BorderRadius.circular(RTRadius.xl),
        boxShadow: [
          BoxShadow(
            color: screenTheme.qrCardShadow,
            blurRadius: RTShadows.lg.blurRadius,
            spreadRadius: RTShadows.lg.spreadRadius,
            offset: RTShadows.lg.offset,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusChip(
            text: isOffline
                ? context.tl('no_internet')
                : context.tl('access_active'),
            isOffline: isOffline,
          ),
          const SizedBox(height: 8),
          Text(
            '${context.tl('access_today')}: $userName',
            style: TextStyles.text.copyWith(
              color: screenTheme.settingsTextSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Center(child: _QrCode(payload: qrPayload)),
          const SizedBox(height: 24),
          Center(
            child: Text(
              context.tl('qr_valid_while_open'),
              textAlign: TextAlign.center,
              style: TextStyles.text.copyWith(
                color: screenTheme.settingsTextSecondary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${context.tl('expires_in')}: ',
                style: TextStyles.text.copyWith(
                  color: screenTheme.settingsTextSecondary,
                ),
              ),
              Text(
                expiresText,
                style: TextStyles.h3.copyWith(color: screenTheme.qrTimerText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 4,
              value: progress,
              backgroundColor: screenTheme.qrTrackBg,
              valueColor: AlwaysStoppedAnimation<Color>(
                screenTheme.qrTrackActive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.isOffline});

  final String text;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    final bg = isOffline ? screenTheme.statusErrorBg : screenTheme.statusOkBg;
    final border = isOffline
        ? screenTheme.statusErrorBorder
        : screenTheme.statusOkBorder;
    final dot = isOffline
        ? screenTheme.statusErrorBorder
        : screenTheme.statusOkBorder;
    final textColor = isOffline
        ? screenTheme.statusErrorText
        : screenTheme.statusOkText;

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: RTSpace.s4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(RTRadius.pill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(text, style: TextStyles.textSemi.copyWith(color: textColor)),
        ],
      ),
    );
  }
}

class _QrCode extends StatelessWidget {
  const _QrCode({required this.payload});

  final String payload;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    final cardColor = AppColorsExt.white;
    final qrInnerColor = AppColorsExt.white;
    if (payload.isEmpty) {
      return Container(
        width: 256,
        height: 256,
        padding: const EdgeInsets.all(RTSpace.s3),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(RTRadius.xl),
          border: Border.all(color: screenTheme.qrTrackBg, width: 4),
        ),
        child: _QrSkeleton(screenTheme: screenTheme),
      );
    }

    return Container(
      width: 256,
      height: 256,
      padding: const EdgeInsets.all(RTSpace.s3),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(RTRadius.xl),
        border: Border.all(color: screenTheme.qrTrackBg, width: 4),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(RTRadius.xl),
          color: qrInnerColor,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(RTRadius.xl),
          child: QrImageView(
            data: payload,
            version: QrVersions.auto,
            size: 224,
            backgroundColor: qrInnerColor,
            eyeStyle: QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: AppColorsExt.black,
            ),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: AppColorsExt.black,
            ),
          ),
        ),
      ),
    );
  }
}

class _QrSkeleton extends StatefulWidget {
  const _QrSkeleton({required this.screenTheme});

  final AppScreenTheme screenTheme;

  @override
  State<_QrSkeleton> createState() => _QrSkeletonState();
}

class _QrSkeletonState extends State<_QrSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qrInnerColor = AppColorsExt.white;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 0.8).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RTRadius.xl),
            color: qrInnerColor,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(RTRadius.xl),
            child: QrImageView(
              data: "qr_code_skeleton_pass_placeholder",
              version: QrVersions.auto,
              size: 224,
              backgroundColor: qrInnerColor,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.grey,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  const _RefreshButton({
    required this.label,
    required this.isLoading,
    required this.isDisabled,
    required this.onTap,
  });

  final String label;
  final bool isLoading;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    final enabled = !isDisabled && !isLoading;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled
              ? screenTheme.qrTrackActive
              : screenTheme.qrTrackActive.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(RTRadius.xl),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColorsExt.white,
                ),
              )
            : Text(
                label,
                style: TextStyles.textSemi.copyWith(color: AppColorsExt.white),
              ),
      ),
    );
  }
}

class _AutoTimeDisabledCard extends StatelessWidget {
  const _AutoTimeDisabledCard({required this.onOpenSettings});

  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(RTSpace.s6),
        decoration: BoxDecoration(
          color: screenTheme.settingsTile,
          borderRadius: BorderRadius.circular(RTRadius.xl),
          boxShadow: [
            BoxShadow(
              color: screenTheme.qrCardShadow,
              blurRadius: RTShadows.lg.blurRadius,
              spreadRadius: RTShadows.lg.spreadRadius,
              offset: RTShadows.lg.offset,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tl('auto_time_disabled_title'),
              style: TextStyles.h4.copyWith(
                color: screenTheme.settingsTextPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.tl('auto_time_disabled_description'),
              style: TextStyles.text.copyWith(
                color: screenTheme.settingsTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onOpenSettings,
                child: Text(context.tl('open_date_time_settings')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
