import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/constants/rt_design_tokens.dart';
import '../../../../core/localization/dictionary_helper.dart';
import '../../../../core/services/onboarding_service.dart';
import '../../../../router/app_router.gr.dart';

@RoutePage()
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textColor = colors.onSurface;
    final subtitleColor = colors.onSurface.withValues(alpha: 0.7);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FadeSlide(
                          delay: const Duration(milliseconds: 100),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColorsExt.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(RTRadius.xl),
                            ),
                            child: Image.asset(
                              AppAssets.horizontalLogoForLocale(
                                Localizations.localeOf(context),
                              ),
                              width: 220,
                              height: 68,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        const _FadeSlide(
                          delay: Duration(milliseconds: 250),
                          child: _FeatureBand(),
                        ),
                        const SizedBox(height: 48),
                        _FadeSlide(
                          delay: const Duration(milliseconds: 400),
                          child: Text(
                            context.tl('onboarding_headline'),
                            textAlign: TextAlign.center,
                            style: TextStyles.h1.copyWith(
                              fontSize: 54 / 1.4,
                              height: 40 / (54 / 1.4),
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _FadeSlide(
                          delay: const Duration(milliseconds: 550),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              context.tl('onboarding_subtitle_1'),
                              textAlign: TextAlign.center,
                              style: TextStyles.text.copyWith(
                                fontSize: 18,
                                height: 1.62,
                                color: subtitleColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _FadeSlide(
                delay: const Duration(milliseconds: 700),
                child: SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [RTColors.purple, RTColors.controlPrimaryActive],
                      ),
                      borderRadius: BorderRadius.circular(RTRadius.xl),
                    ),
                    child: ElevatedButton(
                      onPressed: _finish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        context.tl('continue_action'),
                        style: TextStyles.textSemi.copyWith(
                          color: AppColorsExt.white,
                        ),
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
  }

  Future<void> _finish() async {
    await context.read<OnboardingService>().markSeen();
    if (!mounted) {
      return;
    }
    context.router.replaceAll([const LoginRoute()]);
  }
}

class _FadeSlide extends StatefulWidget {
  const _FadeSlide({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_FadeSlide> createState() => _FadeSlideState();
}

class _FadeSlideState extends State<_FadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}

class _FeatureBand extends StatelessWidget {
  const _FeatureBand();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      width: 295,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 14,
            right: 14,
            top: 20,
            child: Transform.rotate(
              angle: 0.07,
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  color: RTColors.orange.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(RTRadius.xl),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 26,
            child: Transform.rotate(
              angle: -0.012,
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  color: RTColors.purple.withValues(alpha: 0.26),
                  borderRadius: BorderRadius.circular(RTRadius.xl),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _BandIcon(icon: Icons.smartphone_outlined, angle: -0.48),
                    _BandIcon(icon: Icons.shield_outlined),
                    _BandIcon(icon: Icons.bolt_outlined, angle: 0.32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BandIcon extends StatelessWidget {
  const _BandIcon({required this.icon, this.angle = 0});

  final IconData icon;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Transform.rotate(
      angle: angle,
      child: Icon(icon, size: 30, color: isDark ? AppColorsExt.white : AppColorsExt.black),
    );
  }
}
