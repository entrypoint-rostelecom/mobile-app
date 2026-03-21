import 'dart:convert';
import 'dart:typed_data';

import 'package:asn1lib/asn1lib.dart';
import 'package:pointycastle/export.dart';

class RsaSignatureRecoveryService {
  RSAPublicKey parsePublicKeyFromPem(String pem) {
    final normalizedPem = pem.trim();

    if (normalizedPem.contains('-----BEGIN RSA PUBLIC KEY-----')) {
      final der = _decodePem(
        normalizedPem,
        beginMarker: '-----BEGIN RSA PUBLIC KEY-----',
        endMarker: '-----END RSA PUBLIC KEY-----',
      );
      return _parsePkcs1PublicKey(der);
    }

    if (normalizedPem.contains('-----BEGIN PUBLIC KEY-----')) {
      final der = _decodePem(
        normalizedPem,
        beginMarker: '-----BEGIN PUBLIC KEY-----',
        endMarker: '-----END PUBLIC KEY-----',
      );
      return _parseSubjectPublicKeyInfo(der);
    }

    throw const FormatException('Unsupported PEM format for RSA public key');
  }

  Uint8List recoverMessageFromSignature({
    required String base64Signature,
    required String publicKeyPem,
  }) {
    final signatureBytes = _decodeBase64(base64Signature);
    final publicKey = parsePublicKeyFromPem(publicKeyPem);
    return recoverMessageFromSignatureBytes(
      signatureBytes: signatureBytes,
      publicKey: publicKey,
    );
  }

  Uint8List recoverMessageFromSignatureBytes({
    required Uint8List signatureBytes,
    required RSAPublicKey publicKey,
  }) {
    final engine = PKCS1Encoding(RSAEngine())
      ..init(false, PublicKeyParameter<RSAPublicKey>(publicKey));

    try {
      final out = Uint8List(engine.outputBlockSize);
      final outLen = engine.processBlock(
        signatureBytes,
        0,
        signatureBytes.length,
        out,
        0,
      );
      return Uint8List.fromList(out.sublist(0, outLen));
    } on InvalidCipherTextException catch (error) {
      throw StateError(
        'Invalid RSA PKCS#1 v1.5 signature payload: ${error.message}',
      );
    } catch (error) {
      throw StateError('Failed to recover message from RSA signature: $error');
    }
  }

  Uint8List _decodeBase64(String value) {
    try {
      return Uint8List.fromList(base64Decode(value));
    } on FormatException catch (error) {
      throw FormatException('Invalid base64 signature: ${error.message}');
    }
  }

  Uint8List _decodePem(
    String pem, {
    required String beginMarker,
    required String endMarker,
  }) {
    final content = pem
        .replaceAll(beginMarker, '')
        .replaceAll(endMarker, '')
        .replaceAll(RegExp(r'\s'), '');

    if (content.isEmpty) {
      throw const FormatException('PEM does not contain key data');
    }

    try {
      return Uint8List.fromList(base64Decode(content));
    } on FormatException catch (error) {
      throw FormatException('Invalid PEM base64 payload: ${error.message}');
    }
  }

  RSAPublicKey _parsePkcs1PublicKey(Uint8List der) {
    final sequence = ASN1Parser(der).nextObject() as ASN1Sequence;
    final modulus = (sequence.elements[0] as ASN1Integer).valueAsBigInteger;
    final exponent = (sequence.elements[1] as ASN1Integer).valueAsBigInteger;

    return RSAPublicKey(modulus, exponent);
  }

  RSAPublicKey _parseSubjectPublicKeyInfo(Uint8List der) {
    final sequence = ASN1Parser(der).nextObject() as ASN1Sequence;
    final bitString = sequence.elements[1] as ASN1BitString;

    final publicKeyBytes = bitString.contentBytes();
    final publicKeySeq = ASN1Parser(publicKeyBytes).nextObject() as ASN1Sequence;

    final modulus =
        (publicKeySeq.elements[0] as ASN1Integer).valueAsBigInteger;
    final exponent =
        (publicKeySeq.elements[1] as ASN1Integer).valueAsBigInteger;

    return RSAPublicKey(modulus, exponent);
  }
}
