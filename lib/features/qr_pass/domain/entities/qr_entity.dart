import 'package:equatable/equatable.dart';

class QrEntity extends Equatable {
  const QrEntity({required this.payload, required this.expiresAt});

  final String payload;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [payload, expiresAt];
}
