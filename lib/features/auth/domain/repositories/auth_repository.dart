import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({required String login, required String password});
  Future<UserEntity?> restoreSession();
  Future<void> syncPublicKey({
    required int employeeId,
    required String publicKey,
  });
  Future<void> logout();
  Future<UserEntity?> getSavedUser();
}
