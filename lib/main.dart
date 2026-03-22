import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_colors.dart';
import 'core/localization/app_localizations.dart';
import 'core/network/api_client.dart';
import 'core/network/connectivity_service.dart';
import 'core/services/language_service.dart';
import 'core/services/rsa_service.dart';
import 'core/services/rsa_signature_recovery_service.dart';
import 'core/services/secure_storage_service.dart';
import 'core/services/onboarding_service.dart';
import 'core/services/network_time_service.dart';
import 'core/services/device_time_service.dart';
import 'core/services/qr_payload_service.dart';
import 'core/services/screenshot_protection_service.dart';
import 'core/services/unauthorized_event_bus.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_notifier.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/state/auth_bloc.dart';
import 'features/auth/domain/state/session_bloc.dart';
import 'features/connectivity/bloc/connectivity_bloc.dart';
import 'features/qr_pass/domain/state/qr_bloc.dart';
import 'features/settings/domain/state/settings_bloc.dart';
import 'router/app_router.dart';
import 'router/app_router.gr.dart';
import 'uikit/loader/page_loader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final languageService = LanguageService(prefs);
  final currentLanguage = await languageService.getLanguage();
  appRouter = AppRouter();

  runApp(
    MainApp(
      prefs: prefs,
      languageService: languageService,
      currentLanguage: currentLanguage,
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({
    required this.prefs,
    required this.languageService,
    required this.currentLanguage,
    super.key,
  });

  final SharedPreferences prefs;
  final LanguageService languageService;
  final String currentLanguage;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final ConnectivityService _connectivityService;
  late final SecureStorageService _secureStorageService;
  late final DeviceTimeService _deviceTimeService;
  late final ApiClient _apiClient;
  late final AuthRepository _authRepository;
  late final QrPayloadService _qrPayloadService;
  late final OnboardingService _onboardingService;
  late final ScreenshotProtectionService _screenshotProtectionService;
  late final RsaService _rsaService;
  late final RsaSignatureRecoveryService _rsaSignatureRecoveryService;
  late final NetworkTimeService _networkTimeService;
  StreamSubscription<void>? _unauthorizedSubscription;

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeDependencies();
  }

  Future<void> _initializeDependencies() async {
    _connectivityService = ConnectivityService();
    _secureStorageService = SecureStorageService(const FlutterSecureStorage());
    _deviceTimeService = DeviceTimeService();
    _apiClient = ApiClient(
      prefs: widget.prefs,
      secureStorageService: _secureStorageService,
    );
    await _apiClient.initializeCookieJar();
    _rsaService = RsaService(widget.prefs, _secureStorageService);
    _rsaSignatureRecoveryService = RsaSignatureRecoveryService();
    _networkTimeService = const NetworkTimeService();

    _authRepository = AuthRepositoryImpl(
      apiClient: _apiClient,
      prefs: widget.prefs,
      secureStorageService: _secureStorageService,
    );
    _qrPayloadService = QrPayloadService(
      connectivityService: _connectivityService,
      prefs: widget.prefs,
      rsaService: _rsaService,
      rsaSignatureRecoveryService: _rsaSignatureRecoveryService,
      networkTimeService: _networkTimeService,
      deviceTimeService: _deviceTimeService,
      authRepository: _authRepository,
    );
    _onboardingService = OnboardingService(widget.prefs);
    _screenshotProtectionService = ScreenshotProtectionService();
    await _screenshotProtectionService.setEnabled(
      widget.prefs.getBool('block_screenshots') ?? true,
    );

    _unauthorizedSubscription = UnauthorizedEventBus.instance.stream.listen((
      _,
    ) async {
      await _authRepository.logout();
      appRouter.replaceAll([const LoginRoute()]);
    });

    if (!mounted) {
      return;
    }
    setState(() {
      _isInitialized = true;
    });
  }

  @override
  void dispose() {
    _unauthorizedSubscription?.cancel();
    if (_isInitialized) {
      _connectivityService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: PageLoader())),
      );
    }

    return ChangeNotifierProvider<ThemeNotifier>(
      create: (_) => ThemeNotifier(widget.prefs),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<SharedPreferences>.value(value: widget.prefs),
          RepositoryProvider<LanguageService>.value(
            value: widget.languageService,
          ),
          RepositoryProvider<ConnectivityService>.value(
            value: _connectivityService,
          ),
          RepositoryProvider<SecureStorageService>.value(
            value: _secureStorageService,
          ),
          RepositoryProvider<RsaService>.value(value: _rsaService),
          RepositoryProvider<ApiClient>.value(value: _apiClient),
          RepositoryProvider<AuthRepository>.value(value: _authRepository),
          RepositoryProvider<OnboardingService>.value(
            value: _onboardingService,
          ),
          RepositoryProvider<ScreenshotProtectionService>.value(
            value: _screenshotProtectionService,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) =>
                  SessionBloc(authRepository: context.read<AuthRepository>())
                    ..add(SessionStarted()),
            ),
            BlocProvider(
              create: (context) => AuthBloc(
                authRepository: context.read<AuthRepository>(),
                languageService: context.read<LanguageService>(),
                rsaService: _rsaService,
                prefs: context.read<SharedPreferences>(),
              ),
            ),
            BlocProvider(
              create: (context) => ConnectivityBloc(
                connectivityService: context.read<ConnectivityService>(),
              )..add(ConnectivityObserveStarted()),
            ),
            BlocProvider(
              create: (context) => QrBloc(qrPayloadService: _qrPayloadService),
            ),
            BlocProvider(
              create: (context) => SettingsBloc(
                languageService: context.read<LanguageService>(),
                prefs: context.read<SharedPreferences>(),
              )..add(SettingsStarted()),
            ),
          ],
          child: Consumer<ThemeNotifier>(
            builder: (context, themeNotifier, _) {
              return BlocListener<SettingsBloc, SettingsState>(
                listenWhen: (previous, current) {
                  if (previous is SettingsLoaded && current is SettingsLoaded) {
                    return previous.screenshotProtection !=
                        current.screenshotProtection;
                  }
                  return current is SettingsLoaded;
                },
                listener: (context, state) async {
                  if (state is! SettingsLoaded) {
                    return;
                  }
                  await context.read<ScreenshotProtectionService>().setEnabled(
                    state.screenshotProtection,
                  );
                },
                child: BlocBuilder<SettingsBloc, SettingsState>(
                  builder: (context, settingsState) {
                    final code = settingsState is SettingsLoaded
                        ? settingsState.language
                        : widget.currentLanguage;
                    return MaterialApp.router(
                      title: 'RT Entry Point',
                      debugShowCheckedModeBanner: false,
                      theme: AppTheme.light,
                      darkTheme: AppTheme.dark,
                      themeMode: themeNotifier.themeMode,
                      locale: Locale(code),
                      supportedLocales: const [
                        Locale('ru', 'RU'),
                        Locale('en', 'US'),
                      ],
                      localizationsDelegates: const [
                        AppLocalizations.delegate,
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                      routerConfig: appRouter.config(
                        navigatorObservers: () => [],
                      ),
                      builder: (context, child) {
                        final brightness = Theme.of(context).brightness;
                        currentColors.value = brightness == Brightness.dark
                            ? AppColors.dark
                            : AppColors.light;

                        return AnnotatedRegion<SystemUiOverlayStyle>(
                          value: SystemUiOverlayStyle(
                            systemNavigationBarColor: Colors.transparent,
                            systemNavigationBarIconBrightness:
                                brightness == Brightness.dark
                                ? Brightness.light
                                : Brightness.dark,
                            systemNavigationBarContrastEnforced: false,
                          ),
                          child: child!,
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
