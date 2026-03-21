import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required AuthRepository authRepository,
  }) : _authRepository = authRepository,
       super(SessionInitial()) {
    on<SessionStarted>(_onStarted);
    on<SessionRefreshed>(_onRefreshed);
    on<SessionLoggedOut>(_onLoggedOut);
  }

  final AuthRepository _authRepository;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    emit(SessionLoading());
    final user = await _authRepository.restoreSession();
    if (user == null) {
      emit(SessionUnauthenticated());
      return;
    }
    emit(SessionAuthenticated(user));
  }

  Future<void> _onRefreshed(
    SessionRefreshed event,
    Emitter<SessionState> emit,
  ) async {
    final user = await _authRepository.restoreSession();
    if (user == null) {
      emit(SessionUnauthenticated());
      return;
    }
    emit(SessionAuthenticated(user));
  }

  Future<void> _onLoggedOut(
    SessionLoggedOut event,
    Emitter<SessionState> emit,
  ) async {
    await _authRepository.logout();
    emit(SessionUnauthenticated());
  }
}

sealed class SessionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SessionStarted extends SessionEvent {}

class SessionRefreshed extends SessionEvent {}

class SessionLoggedOut extends SessionEvent {}

sealed class SessionState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SessionInitial extends SessionState {}

class SessionLoading extends SessionState {}

class SessionUnauthenticated extends SessionState {}

class SessionAuthenticated extends SessionState {
  SessionAuthenticated(this.user);
  final UserEntity user;

  @override
  List<Object?> get props => [user];
}
