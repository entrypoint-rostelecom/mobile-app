import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/language_service.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required LanguageService languageService, required SharedPreferences prefs})
      : _languageService = languageService,
        _prefs = prefs,
        super(SettingsInitial()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsLanguageChanged>(_onLanguageChanged);
    on<SettingsScreenshotProtectionChanged>(_onScreenshotProtectionChanged);
  }

  final LanguageService _languageService;
  final SharedPreferences _prefs;

  Future<void> _onStarted(SettingsStarted event, Emitter<SettingsState> emit) async {
    final language = await _languageService.getLanguage();
    final savedTheme = _prefs.getString('theme_mode') ?? ThemeMode.system.name;
    final screenshotProtection = _prefs.getBool('block_screenshots') ?? true;
    final timeSyncEnabled = _prefs.getBool('time_sync_enabled') ?? true;
    emit(
      SettingsLoaded(
        language: language,
        themeMode: savedTheme,
        screenshotProtection: screenshotProtection,
        timeSyncEnabled: timeSyncEnabled,
      ),
    );
  }

  Future<void> _onLanguageChanged(
    SettingsLanguageChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _languageService.setLanguage(event.languageCode);
    final current = state;
    if (current is SettingsLoaded) {
      emit(
        SettingsLoaded(
          language: event.languageCode,
          themeMode: current.themeMode,
          screenshotProtection: current.screenshotProtection,
          timeSyncEnabled: current.timeSyncEnabled,
        ),
      );
    }
  }

  Future<void> _onScreenshotProtectionChanged(
    SettingsScreenshotProtectionChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _prefs.setBool('block_screenshots', event.value);
    final current = state;
    if (current is SettingsLoaded) {
      emit(
        SettingsLoaded(
          language: current.language,
          themeMode: current.themeMode,
          screenshotProtection: event.value,
          timeSyncEnabled: current.timeSyncEnabled,
        ),
      );
    }
  }

 
}

sealed class SettingsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent {}

class SettingsLanguageChanged extends SettingsEvent {
  SettingsLanguageChanged(this.languageCode);

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

class SettingsScreenshotProtectionChanged extends SettingsEvent {
  SettingsScreenshotProtectionChanged(this.value);

  final bool value;

  @override
  List<Object?> get props => [value];
}



sealed class SettingsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoaded extends SettingsState {
  SettingsLoaded({
    required this.language,
    required this.themeMode,
    required this.screenshotProtection,
    required this.timeSyncEnabled,
  });

  final String language;
  final String themeMode;
  final bool screenshotProtection;
  final bool timeSyncEnabled;

  @override
  List<Object?> get props => [
    language,
    themeMode,
    screenshotProtection,
    timeSyncEnabled,
  ];
}
