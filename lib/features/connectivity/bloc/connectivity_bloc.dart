import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/connectivity_service.dart';

class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  ConnectivityBloc({required ConnectivityService connectivityService})
      : _connectivityService = connectivityService,
        super(ConnectivityInitial()) {
    on<ConnectivityObserveStarted>(_onObserveStarted);
    on<_ConnectivityChanged>(_onChanged);
  }

  final ConnectivityService _connectivityService;
  StreamSubscription<bool>? _subscription;

  Future<void> _onObserveStarted(
    ConnectivityObserveStarted event,
    Emitter<ConnectivityState> emit,
  ) async {
    final isOnline = await _connectivityService.isOnline();
    emit(isOnline ? ConnectivityOnline() : ConnectivityOffline());

    await _subscription?.cancel();
    _subscription = _connectivityService.status.listen((isConnected) {
      add(_ConnectivityChanged(isConnected));
    });
  }

  void _onChanged(_ConnectivityChanged event, Emitter<ConnectivityState> emit) {
    emit(event.isOnline ? ConnectivityOnline() : ConnectivityOffline());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

sealed class ConnectivityEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ConnectivityObserveStarted extends ConnectivityEvent {}

class _ConnectivityChanged extends ConnectivityEvent {
  _ConnectivityChanged(this.isOnline);

  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

sealed class ConnectivityState extends Equatable {
  bool get isOnline;

  @override
  List<Object?> get props => [];
}

class ConnectivityInitial extends ConnectivityState {
  @override
  bool get isOnline => true;
}

class ConnectivityOnline extends ConnectivityState {
  @override
  bool get isOnline => true;
}

class ConnectivityOffline extends ConnectivityState {
  @override
  bool get isOnline => false;
}
