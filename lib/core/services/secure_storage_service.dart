import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService(this._storage);

  static const jwtKey = 'USR_JWT';
  static const passwordKey = 'USR_PASSWORD';
  static const privateKeyKey = 'ed25519_private_key_b64';
  static const publicKeyKey = 'ed25519_public_key_b64';
  static const rsaPrivateKeyPem = 'rsa_private_key_pem';
  static const rsaPublicKeyPem = 'rsa_public_key_pem';

  final FlutterSecureStorage _storage;

  Future<String?> getJwtToken() {
    return _storage.read(key: jwtKey);
  }

  Future<void> setJwtToken(String token) {
    return _storage.write(key: jwtKey, value: token);
  }

  Future<void> clearJwtToken() {
    return _storage.delete(key: jwtKey);
  }

  Future<String?> getPassword() {
    return _storage.read(key: passwordKey);
  }

  Future<void> setPassword(String password) {
    return _storage.write(key: passwordKey, value: password);
  }

  Future<void> clearPassword() {
    return _storage.delete(key: passwordKey);
  }

  Future<String?> getPrivateKey() {
    return _storage.read(key: privateKeyKey);
  }

  Future<void> setPrivateKey(String privateKey) {
    return _storage.write(key: privateKeyKey, value: privateKey);
  }

  Future<void> clearPrivateKey() {
    return _storage.delete(key: privateKeyKey);
  }

  Future<String?> getPublicKey() {
    return _storage.read(key: publicKeyKey);
  }

  Future<void> setPublicKey(String publicKey) {
    return _storage.write(key: publicKeyKey, value: publicKey);
  }

  Future<void> clearPublicKey() {
    return _storage.delete(key: publicKeyKey);
  }

  Future<String?> getRsaPrivateKeyPem() {
    return _storage.read(key: rsaPrivateKeyPem);
  }

  Future<void> setRsaPrivateKeyPem(String pem) {
    return _storage.write(key: rsaPrivateKeyPem, value: pem);
  }

  Future<void> clearRsaPrivateKeyPem() {
    return _storage.delete(key: rsaPrivateKeyPem);
  }

  Future<String?> getRsaPublicKeyPem() {
    return _storage.read(key: rsaPublicKeyPem);
  }

  Future<void> setRsaPublicKeyPem(String pem) {
    return _storage.write(key: rsaPublicKeyPem, value: pem);
  }

  Future<void> clearRsaPublicKeyPem() {
    return _storage.delete(key: rsaPublicKeyPem);
  }
}
