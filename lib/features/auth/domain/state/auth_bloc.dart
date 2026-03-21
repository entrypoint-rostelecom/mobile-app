import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/app_errors.dart';
import '../../../../core/services/rsa_service.dart';
import '../../../../core/services/language_service.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository authRepository,
    required LanguageService languageService,
    required RsaService rsaService,
    required SharedPreferences prefs,
  }) : _authRepository = authRepository,
      _languageService = languageService,
      _rsaService = rsaService,
       _prefs = prefs,
       super(AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthPublicKeySyncRequested>(_onPublicKeySyncRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  static const _lastOnlineAtKey = 'last_online_at_unix';
  static const _lastKeySyncAtKey = 'last_key_sync_at_unix';

  final AuthRepository _authRepository;
  final LanguageService _languageService;
  final RsaService _rsaService;
  final SharedPreferences _prefs;

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.login(
        login: event.login,
        password: event.password,
      );
      final lang = await _languageService.getLanguage();
      emit(AuthSuccess(user: user, language: lang));
    } catch (error) {
      final appError = error is AppError ? error : AppError.from(error);
      emit(AuthFailure(appError));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    await _rsaService.clearKeys();
    await _prefs.remove(_lastOnlineAtKey);
    await _prefs.remove(_lastKeySyncAtKey);
    emit(AuthLoggedOut());
  }

  Future<void> _onPublicKeySyncRequested(
    AuthPublicKeySyncRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (event.user.id == null) {
        return;
      }

      final nowUnix = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final lastSyncUnix = _prefs.getInt(_lastKeySyncAtKey);
      final shouldRotate =
          lastSyncUnix == null ||
          (nowUnix - lastSyncUnix) >= const Duration(days: 7).inSeconds;

      if (shouldRotate) {
        await _rsaService.regenerateKeyPair();
      } else {
        await _rsaService.ensureKeyPair();
      }

      final publicKey = await _rsaService.getPublicKeyPem();
      await _authRepository.syncPublicKey(
        employeeId: event.user.id!,
        publicKey: publicKey,
      );

      await _prefs.setInt(_lastOnlineAtKey, nowUnix);
      await _prefs.setInt(_lastKeySyncAtKey, nowUnix);
    } catch (_) {
      // Sync failure must not break login flow.
    }
  }
}

sealed class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  AuthLoginRequested({required this.login, required this.password});

  final String login;
  final String password;

  @override
  List<Object?> get props => [login, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthPublicKeySyncRequested extends AuthEvent {
  AuthPublicKeySyncRequested({required this.user});

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthLoggedOut extends AuthState {}

class AuthSuccess extends AuthState {
  AuthSuccess({required this.user, required this.language});

  final UserEntity user;
  final String language;

  @override
  List<Object?> get props => [user, language];
}

class AuthFailure extends AuthState {
  AuthFailure(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}
