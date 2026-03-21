import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secure_storage_service.dart';

class Ed25519Service {
  Ed25519Service(this._prefs, this._secureStorageService);

  static const _createdAtKey = 'ed25519_created_at_unix';

  final SharedPreferences _prefs;
  final SecureStorageService _secureStorageService;
  final Ed25519 _algorithm = Ed25519();

  Future<void> ensureKeyPair() async {
    final privateKey = await _secureStorageService.getPrivateKey();
    final publicKey = await _secureStorageService.getPublicKey();
    if (privateKey?.isNotEmpty == true && publicKey?.isNotEmpty == true) {
      return;
    }

    final keyPair = await _algorithm.newKeyPair();
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final publicKeyBytes = (await keyPair.extractPublicKey()).bytes;

    await _secureStorageService.setPrivateKey(base64Encode(privateKeyBytes));
    await _secureStorageService.setPublicKey(base64Encode(publicKeyBytes));
    await _prefs.setInt(_createdAtKey, _nowUnixSeconds());
  }

  Future<void> regenerateKeyPair() async {
    final keyPair = await _algorithm.newKeyPair();
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final publicKeyBytes = (await keyPair.extractPublicKey()).bytes;

    await _secureStorageService.setPrivateKey(base64Encode(privateKeyBytes));
    await _secureStorageService.setPublicKey(base64Encode(publicKeyBytes));
    await _prefs.setInt(_createdAtKey, _nowUnixSeconds());
  }

  int? getKeyCreatedAtUnix() {
    return _prefs.getInt(_createdAtKey);
  }

  bool isKeyOlderThan(Duration duration) {
    final createdAt = getKeyCreatedAtUnix();
    if (createdAt == null) {
      return true;
    }
    final ageSeconds = _nowUnixSeconds() - createdAt;
    return ageSeconds > duration.inSeconds;
  }

  Future<String> getPublicKeyBase64() async {
    await ensureKeyPair();
    return (await _secureStorageService.getPublicKey())!;
  }

  Future<String> signUnixTimeBase64(int unixSeconds) async {
    await ensureKeyPair();
    final privateKeyEncoded = await _secureStorageService.getPrivateKey();
    final publicKeyEncoded = await _secureStorageService.getPublicKey();
    if (privateKeyEncoded == null || publicKeyEncoded == null) {
      throw StateError('Ed25519 key pair is not initialized');
    }

    final privateKey = base64Decode(privateKeyEncoded);
    final publicKey = base64Decode(publicKeyEncoded);

    final keyPair = SimpleKeyPairData(
      privateKey,
      type: KeyPairType.ed25519,
      publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
    );

    final message = utf8.encode(unixSeconds.toString());
    final signature = await _algorithm.sign(message, keyPair: keyPair);
    return base64Encode(signature.bytes);
  }

  Future<void> clearKeys() async {
    await _secureStorageService.clearPrivateKey();
    await _secureStorageService.clearPublicKey();
    await _prefs.remove(_createdAtKey);
  }

  int _nowUnixSeconds() {
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }
}
