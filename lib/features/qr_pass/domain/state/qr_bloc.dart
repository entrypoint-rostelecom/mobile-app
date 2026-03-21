import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_errors.dart';
import '../../../../core/services/qr_payload_service.dart';
import '../entities/qr_entity.dart';

class QrBloc extends Bloc<QrEvent, QrState> {
  QrBloc({required QrPayloadService qrPayloadService})
    : _qrPayloadService = qrPayloadService,
      super(QrInitial()) {
    on<QrGenerateRequested>(_onGenerateRequested);
    on<QrLifecycleResumed>(_onLifecycleResumed);
    on<_QrTicked>(_onTicked);
  }

  final QrPayloadService _qrPayloadService;
  Timer? _tickTimer;

  Future<void> _onGenerateRequested(
    QrGenerateRequested event,
    Emitter<QrState> emit,
  ) async {
    emit(QrLoading());
    try {
      final payload = await _qrPayloadService.generatePayload();
      final qr = QrEntity(
        payload: payload,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );
      _startTicking(qr.expiresAt);
      emit(QrLoaded(qr: qr, secondsLeft: _secondsLeft(qr.expiresAt)));
    } catch (error) {
      final appError = error is AppError ? error : UnknownError(error.toString());
      emit(QrFailure(appError));
    }
  }

  void _onTicked(_QrTicked event, Emitter<QrState> emit) {
    final current = state;
    if (current is! QrLoaded) {
      return;
    }

    final left = _secondsLeft(current.qr.expiresAt);
    if (left <= 0) {
      _tickTimer?.cancel();
      emit(const QrExpired());
      return;
    }

    emit(QrLoaded(qr: current.qr, secondsLeft: left));
  }

  void _onLifecycleResumed(QrLifecycleResumed event, Emitter<QrState> emit) {
    final current = state;
    if (current is! QrLoaded) {
      return;
    }

    final left = _secondsLeft(current.qr.expiresAt);
    if (left <= 0) {
      _tickTimer?.cancel();
      emit(const QrExpired());
      return;
    }

    emit(QrLoaded(qr: current.qr, secondsLeft: left));
  }

  int _secondsLeft(DateTime expiresAt) {
    return expiresAt.difference(DateTime.now()).inSeconds.clamp(0, 999999);
  }

  void _startTicking(DateTime expiresAt) {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) {
        return;
      }
      add(_QrTicked(expiresAt));
    });
  }

  @override
  Future<void> close() {
    _tickTimer?.cancel();
    return super.close();
  }
}

sealed class QrEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class QrGenerateRequested extends QrEvent {}

class QrLifecycleResumed extends QrEvent {}

class _QrTicked extends QrEvent {
  _QrTicked(this.expiresAt);

  final DateTime expiresAt;

  @override
  List<Object?> get props => [expiresAt];
}

sealed class QrState extends Equatable {
  const QrState();

  @override
  List<Object?> get props => [];
}

class QrInitial extends QrState {}

class QrLoading extends QrState {}

class QrLoaded extends QrState {
  const QrLoaded({required this.qr, required this.secondsLeft});

  final QrEntity qr;
  final int secondsLeft;

  @override
  List<Object?> get props => [qr, secondsLeft];
}

class QrExpired extends QrState {
  const QrExpired();
}

class QrFailure extends QrState {
  const QrFailure(this.error);

  final AppError error;

  String get message => error.message;

  @override
  List<Object?> get props => [error];
}
