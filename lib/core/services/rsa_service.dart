import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:asn1lib/asn1lib.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secure_storage_service.dart';

class RsaService {
  RsaService(this._prefs, this._secureStorageService);

  static const _createdAtKey = 'rsa_created_at_unix';

  final SharedPreferences _prefs;
  final SecureStorageService _secureStorageService;

  Future<void> ensureKeyPair() async {
    final privatePem = await _secureStorageService.getRsaPrivateKeyPem();
    final publicPem = await _secureStorageService.getRsaPublicKeyPem();
    if (privatePem?.isNotEmpty == true && publicPem?.isNotEmpty == true) {
      try {
        _parsePrivateKeyFromPem(privatePem!);
        _decodePem(
          publicPem!,
          '-----BEGIN PUBLIC KEY-----',
          '-----END PUBLIC KEY-----',
        );
        return;
      } catch (_) {
        // Stored key material is corrupted or from an older incompatible format.
      }
    }
    await regenerateKeyPair();
  }

  Future<void> regenerateKeyPair({int bitLength = 2048}) async {
    final pair = _generateKeyPair(bitLength: bitLength);
    final private = pair.privateKey as RSAPrivateKey;
    final public = pair.publicKey as RSAPublicKey;

    final privatePem = _encodePrivateKeyToPem(private);
    final publicPem = _encodePublicKeyToPemSpki(public);

    await _secureStorageService.setRsaPrivateKeyPem(privatePem);
    await _secureStorageService.setRsaPublicKeyPem(publicPem);
    await _prefs.setInt(_createdAtKey, _nowUnixSeconds());
  }

  bool isKeyOlderThan(Duration duration) {
    final createdAt = _prefs.getInt(_createdAtKey);
    if (createdAt == null) return true;
    final age = _nowUnixSeconds() - createdAt;
    return age > duration.inSeconds;
  }

  Future<String> getPublicKeyPem() async {
    await ensureKeyPair();
    return (await _secureStorageService.getRsaPublicKeyPem())!;
  }

  Future<String> signUnixTimeBase64(int unixSeconds) async {
    await ensureKeyPair();
    final privatePem = await _secureStorageService.getRsaPrivateKeyPem();
    if (privatePem == null) throw StateError('RSA private key missing');

    late final RSAPrivateKey privateKey;
    try {
      privateKey = _parsePrivateKeyFromPem(privatePem);
    } catch (_) {
      await regenerateKeyPair();
      final refreshedPrivatePem = await _secureStorageService.getRsaPrivateKeyPem();
      if (refreshedPrivatePem == null || refreshedPrivatePem.isEmpty) {
        throw StateError('RSA private key regeneration failed');
      }
      privateKey = _parsePrivateKeyFromPem(refreshedPrivatePem);
    }
    final message = utf8.encode(unixSeconds.toString());

    final engine = PKCS1Encoding(RSAEngine())
      ..init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));

    final input = Uint8List.fromList(message);
    final out = Uint8List(engine.outputBlockSize);
    final outLen = engine.processBlock(input, 0, input.length, out, 0);
    return base64Encode(out.sublist(0, outLen));
  }

  Future<void> clearKeys() async {
    await _secureStorageService.clearRsaPrivateKeyPem();
    await _secureStorageService.clearRsaPublicKeyPem();
    await _prefs.remove(_createdAtKey);
  }

  AsymmetricKeyPair<PublicKey, PrivateKey> _generateKeyPair({int bitLength = 2048}) {
    final secureRandom = _secureRandom();
    final keyParams = RSAKeyGeneratorParameters(BigInt.from(65537), bitLength, 64);
    final params = ParametersWithRandom(keyParams, secureRandom);
    final generator = RSAKeyGenerator();
    generator.init(params);
    return generator.generateKeyPair();
  }

  SecureRandom _secureRandom() {
    final secureRandom = FortunaRandom();
    final seed = <int>[];
    final rnd = Random.secure();
    for (int i = 0; i < 32; i++) {
      seed.add(rnd.nextInt(256));
    }
    secureRandom.seed(KeyParameter(Uint8List.fromList(seed)));
    return secureRandom;
  }

  String _encodePublicKeyToPemSpki(RSAPublicKey publicKey) {
    final modulus = publicKey.modulus;
    final exponent = publicKey.exponent;
    if (modulus == null || exponent == null) {
      throw StateError('RSA public key is incomplete');
    }

    final algorithmSeq = ASN1Sequence();
    final algorithmOid = ASN1ObjectIdentifier.fromComponentString(
      '1.2.840.113549.1.1.1',
    );
    algorithmSeq.add(algorithmOid);
    algorithmSeq.add(ASN1Null());

    final publicKeySeq = ASN1Sequence();
    publicKeySeq.add(ASN1Integer(modulus));
    publicKeySeq.add(ASN1Integer(exponent));
    final publicKeyBitString = ASN1BitString(
      Uint8List.fromList(publicKeySeq.encodedBytes),
    );

    final topLevelSeq = ASN1Sequence();
    topLevelSeq.add(algorithmSeq);
    topLevelSeq.add(publicKeyBitString);

    final pem = base64.encode(topLevelSeq.encodedBytes);
    final chunks = _chunk(pem);
    return '-----BEGIN PUBLIC KEY-----\n${chunks.join('\n')}\n-----END PUBLIC KEY-----';
  }

  String _encodePrivateKeyToPem(RSAPrivateKey privateKey) {
    final n = privateKey.n;
    final publicExponent = privateKey.publicExponent;
    final privateExponent = privateKey.privateExponent;
    final p = privateKey.p;
    final q = privateKey.q;
    if (n == null ||
        publicExponent == null ||
        privateExponent == null ||
        p == null ||
        q == null) {
      throw StateError('RSA private key is incomplete');
    }

    final seq = ASN1Sequence();
    seq.add(ASN1Integer(BigInt.from(0))); // version
    seq.add(ASN1Integer(n));
    seq.add(ASN1Integer(publicExponent));
    seq.add(ASN1Integer(privateExponent));
    seq.add(ASN1Integer(p));
    seq.add(ASN1Integer(q));
    seq.add(ASN1Integer(privateExponent % (p - BigInt.one)));
    seq.add(ASN1Integer(privateExponent % (q - BigInt.one)));
    seq.add(ASN1Integer(q.modInverse(p)));

    final pem = base64.encode(seq.encodedBytes);
    final chunks = _chunk(pem);
    return '-----BEGIN RSA PRIVATE KEY-----\n${chunks.join('\n')}\n-----END RSA PRIVATE KEY-----';
  }

  RSAPrivateKey _parsePrivateKeyFromPem(String pem) {
    final der = _decodePem(pem, '-----BEGIN RSA PRIVATE KEY-----', '-----END RSA PRIVATE KEY-----');
    final seq = ASN1Parser(der).nextObject() as ASN1Sequence;
    final modulus = (seq.elements[1] as ASN1Integer).valueAsBigInteger;
    final privateExp = (seq.elements[3] as ASN1Integer).valueAsBigInteger;
    final p = (seq.elements[4] as ASN1Integer).valueAsBigInteger;
    final q = (seq.elements[5] as ASN1Integer).valueAsBigInteger;
    return RSAPrivateKey(modulus, privateExp, p, q);
  }

  Uint8List _decodePem(String pem, String begin, String end) {
    final content = pem.replaceAll(begin, '').replaceAll(end, '').replaceAll(RegExp(r'\s'), '');
    return Uint8List.fromList(base64.decode(content));
  }

  List<String> _chunk(String input, {int chunkSize = 64}) {
    final chunks = <String>[];
    for (var i = 0; i < input.length; i += chunkSize) {
      chunks.add(input.substring(i, i + chunkSize > input.length ? input.length : i + chunkSize));
    }
    return chunks;
  }

  int _nowUnixSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;
}
