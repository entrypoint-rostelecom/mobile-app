import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/constants/rt_design_tokens.dart';
import '../../../../core/localization/dictionary_helper.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_notifier.dart';
import '../../../../router/app_router.gr.dart';
import '../../../../uikit/appbars/second_app_bar.dart';
import '../../../../uikit/buttons/switches/app_switch.dart';
import '../../../auth/domain/state/session_bloc.dart';
import '../../domain/state/settings_bloc.dart';

@RoutePage()
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Scaffold(
      appBar: SecondAppBar(useBackButton: true, title: context.tl('settings')),
      backgroundColor: screenTheme.settingsBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  final loaded = state is SettingsLoaded ? state : null;
                  final language = loaded?.language ?? 'ru';
                  final screenshotProtection =
                      loaded?.screenshotProtection ?? true;
                  final themeNotifier = context.watch<ThemeNotifier>();
                  final platformBrightness = MediaQuery.platformBrightnessOf(
                    context,
                  );
                  final isDark = themeNotifier.isDarkFor(platformBrightness);
                  final themeSubtitle = !themeNotifier.hasSavedThemeMode
                      ? context.tl('system')
                      : isDark
                      ? context.tl('dark')
                      : context.tl('light');
                  final session = context.watch<SessionBloc>().state;
                  final userName = session is SessionAuthenticated
                      ? session.user.login
                      : 'admin';

                  return ListView(
                    padding: const EdgeInsets.only(bottom: RTSpace.s4),
                    children: [
                      _Section(
                        title: context.tl('profile_section'),
                        child: _ProfileTile(
                          name: userName,
                          email: '$userName@rt.ru',
                        ),
                      ),
                      _Section(
                        title: context.tl('language'),
                        child: Column(
                          children: [
                            _LanguageTile(
                              label: 'Русский',
                              active: language == 'ru',
                              onTap: () {
                                context.read<SettingsBloc>().add(
                                  SettingsLanguageChanged('ru'),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            _LanguageTile(
                              label: 'English',
                              active: language == 'en',
                              onTap: () {
                                context.read<SettingsBloc>().add(
                                  SettingsLanguageChanged('en'),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      _Section(
                        title: context.tl('theme'),
                        child: _SettingsSwitchTile(
                          icon: Icons.dark_mode_outlined,
                          title: context.tl('dark_theme'),
                          subtitle: themeSubtitle,
                          value: isDark,
                          onChanged: (value) {
                            context.read<ThemeNotifier>().setThemeMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                          },
                        ),
                      ),
                      _Section(
                        title: context.tl('security_section'),
                        child: Column(
                          children: [
                            _SettingsSwitchTile(
                              icon: Icons.shield_outlined,
                              title: context.tl('block_screenshots'),
                              subtitle: context.tl('qr_protection'),
                              value: screenshotProtection,
                              onChanged: (value) {
                                context.read<SettingsBloc>().add(
                                  SettingsScreenshotProtectionChanged(value),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      _Section(
                        title: context.tl('session_section'),
                        showDivider: false,
                        child: _LogoutTile(
                          onTap: () {
                            context.read<SessionBloc>().add(SessionLoggedOut());
                            context.router.replaceAll([const LoginRoute()]);
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: RTSpace.s6),
                        child: Text(
                          context.tl('settings_footer'),
                          textAlign: TextAlign.center,
                          style: TextStyles.textSmall.copyWith(
                            color: screenTheme.settingsTextTertiary,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.showDivider = true,
  });

  final String title;
  final Widget child;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(color: screenTheme.settingsSectionDivider),
              )
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(
        RTSpace.s6,
        RTSpace.s6,
        RTSpace.s6,
        RTSpace.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyles.textSSemi.copyWith(
              color: screenTheme.settingsTextSecondary,
            ),
          ),
          const SizedBox(height: RTSpace.s4),
          child,
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Container(
      height: 80,
      padding: const EdgeInsets.all(RTSpace.s4),
      decoration: BoxDecoration(
        color: screenTheme.settingsTile,
        borderRadius: BorderRadius.circular(RTRadius.xl),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: screenTheme.languageActiveBorder,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_outline, color: AppColorsExt.white),
          ),
          const SizedBox(width: RTSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.textSemi.copyWith(
                    color: screenTheme.settingsTextPrimary,
                  ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.text.copyWith(
                    color: screenTheme.settingsTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return InkWell(
      borderRadius: BorderRadius.circular(RTRadius.xl),
      onTap: onTap,
      child: Container(
        height: active ? 60 : 56,
        padding: EdgeInsets.symmetric(horizontal: active ? 18 : RTSpace.s4),
        decoration: BoxDecoration(
          color: active
              ? screenTheme.languageActiveBg
              : screenTheme.settingsTile,
          borderRadius: BorderRadius.circular(RTRadius.xl),
          border: active
              ? Border.all(color: screenTheme.languageActiveBorder, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.language,
              size: 20,
              color: active
                  ? screenTheme.languageActiveBorder
                  : screenTheme.settingsTextPrimary,
            ),
            const SizedBox(width: RTSpace.s3),
            Expanded(
              child: Text(
                label,
                style: (active ? TextStyles.textSemi : TextStyles.text)
                    .copyWith(
                      color: active
                          ? screenTheme.languageActiveBorder
                          : screenTheme.settingsTextPrimary,
                    ),
              ),
            ),
            if (active)
              SizedBox(
                width: 8,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: screenTheme.languageActiveBorder,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return Container(
      height: 76,
      padding: const EdgeInsets.all(RTSpace.s4),
      decoration: BoxDecoration(
        color: screenTheme.settingsTile,
        borderRadius: BorderRadius.circular(RTRadius.xl),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: screenTheme.settingsTextPrimary),
          const SizedBox(width: RTSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyles.text.copyWith(
                    color: screenTheme.settingsTextPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyles.textSmall.copyWith(
                    color: screenTheme.settingsTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenTheme = Theme.of(context).extension<AppScreenTheme>()!;
    return InkWell(
      borderRadius: BorderRadius.circular(RTRadius.xl),
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: RTSpace.s4),
        decoration: BoxDecoration(
          color: screenTheme.logoutBg,
          borderRadius: BorderRadius.circular(RTRadius.xl),
        ),
        child: Row(
          children: [
            Icon(Icons.logout, color: screenTheme.logoutText, size: 20),
            const SizedBox(width: RTSpace.s3),
            Expanded(
              child: Text(
                context.tl('logout_of_account'),
                style: TextStyles.text.copyWith(color: screenTheme.logoutText),
              ),
            ),
            Icon(Icons.chevron_right, color: screenTheme.logoutText, size: 20),
          ],
        ),
      ),
    );
  }
}
