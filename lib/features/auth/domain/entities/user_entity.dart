import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    this.id,
    this.fullName,
    required this.login,
    required this.accessToken,
  });

  final int? id;
  final String? fullName;
  final String login;
  final String accessToken;

  factory UserEntity.fromLoginJson(
    Map<String, dynamic> json,
    String fallbackLogin,
  ) {
    final token =
        (json['accessToken'] as String?)?.trim() ??
        (json['access_token'] as String?)?.trim() ??
        '';
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};
    final userLogin = (userMap['login'] as String?)?.trim();
    final userFullName = (userMap['full_name'] as String?)?.trim();
    final rawUserId = userMap['id'];
    final userId = switch (rawUserId) {
      num value => value.toInt(),
      String value => int.tryParse(value.trim()),
      _ => null,
    };
    return UserEntity(
      id: userId,
      fullName: userFullName,
      login: userLogin?.isNotEmpty == true ? userLogin! : fallbackLogin,
      accessToken: token,
    );
  }

  @override
  List<Object?> get props => [id, fullName, login, accessToken];
}
