import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_fonts.dart';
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
    const accent = Color(0xFF7000FF);
    const subAccent = Color(0xFF3A0479);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(context.tl('skip')),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 620),
                    child: Column(
                      children: [
                        const SizedBox(height: 18),
                        Image.asset(
                          AppAssets.horizontalLogoForLocale(
                            Localizations.localeOf(context),
                          ),
                          width: 154,
                          height: 48,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 18),
                        const _FeatureBand(),
                        const SizedBox(height: 34),
                        Text(
                          context.tl('onboarding_headline'),
                          textAlign: TextAlign.center,
                          style: TextStyles.h1.copyWith(
                            fontSize: 54 / 1.4,
                            height: 40 / (54 / 1.4),
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            context.tl('onboarding_subtitle_1'),
                            textAlign: TextAlign.center,
                            style: TextStyles.text.copyWith(
                              fontSize: 18,
                              height: 1.62,
                              color: subAccent.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B00FF), Color(0xFF5A00FF)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: Text(context.tl('continue_action')),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          context.tl('onboarding_security_details_hint'),
                        ),
                      ),
                    );
                },
                child: Text(
                  context.tl('onboarding_security_details'),
                  style: TextStyles.textSemi.copyWith(color: accent),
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
                  color: const Color(0xFFF0C9BA),
                  borderRadius: BorderRadius.circular(18),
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
                  color: const Color(0xFFDCA6CA),
                  borderRadius: BorderRadius.circular(18),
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
    return Transform.rotate(
      angle: angle,
      child: Icon(icon, size: 30, color: const Color(0xFF12151F)),
    );
  }
}
