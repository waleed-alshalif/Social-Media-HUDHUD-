// lib/core/Service/encryption_service.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hudhud/core/Service/rest_api_service.dart';

class EncryptionService {
  final RestApiService _restApiService;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const _kPriv = 'enc_private_key';
  static const _kPub  = 'enc_public_key';

  final _x25519 = X25519();
  final _aesGcm = AesGcm.with256bits();

  SimpleKeyPair?  _myKeyPair;
  String?         _myPublicKeyBase64;

  final Map<String, String>    _peerKeyCache = {};
  final Map<String, SecretKey> _aesKeyCache  = {};

  EncryptionService({required RestApiService restApiService})
      : _restApiService = restApiService;

  // ─── Public API ───────────────────────────────────────────────────────────

  Future<void> initialize(String myUsername) async {
    await _loadOrGenerate();
    final ok = await _restApiService.setUserPublicKey(
      myUsername, _myPublicKeyBase64!,
    );
    debugPrint(ok
        ? '🔑 EncryptionService ready – public key uploaded'
        : '⚠️  EncryptionService ready – could not upload public key');
  }

  Future<String> encryptForUser(String plaintext, String peerUsername) async {
    final peerKey = await _fetchPeerKey(peerUsername);
    if (peerKey == null) return plaintext;

    try {
      final aesKey    = await _aesKeyFor(peerKey);
      final secretBox = await _aesGcm.encrypt(
        utf8.encode(plaintext),
        secretKey: aesKey,
      );

      final packed = Uint8List.fromList([
        ...secretBox.nonce,
        ...secretBox.cipherText,
        ...secretBox.mac.bytes,
      ]);
      return 'ENC:${base64Encode(packed)}';
    } catch (e) {
      debugPrint('❌ Encrypt error: $e');
      return plaintext;
    }
  }

  Future<String> decryptFromUser(String body, String peerUsername) async {
    if (!body.startsWith('ENC:')) return body;

    final peerKey = await _fetchPeerKey(peerUsername);
    if (peerKey == null) return '[رسالة مشفرة]';

    try {
      final aesKey = await _aesKeyFor(peerKey);
      final packed  = base64Decode(body.substring(4));

      const nonceLen = 12;
      const macLen   = 16;
      final nonce  = packed.sublist(0, nonceLen);
      final mac    = packed.sublist(packed.length - macLen);
      final cipher = packed.sublist(nonceLen, packed.length - macLen);

      final plain = await _aesGcm.decrypt(
        SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
        secretKey: aesKey,
      );
      return utf8.decode(plain);
    } catch (e) {
      debugPrint('❌ Decrypt error: $e');
      return '[فشل فك التشفير]';
    }
  }

  void clearCache() {
    _peerKeyCache.clear();
    _aesKeyCache.clear();
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  Future<void> _loadOrGenerate() async {
    final storedPriv = await _secureStorage.read(key: _kPriv);
    final storedPub  = await _secureStorage.read(key: _kPub);

    if (storedPriv != null && storedPub != null) {
      // ✅ Reconstruct from stored bytes — no .d needed
      _myKeyPair = SimpleKeyPairData(
        base64Decode(storedPriv),
        publicKey: SimplePublicKey(
          base64Decode(storedPub),
          type: KeyPairType.x25519,
        ),
        type: KeyPairType.x25519,
      );
      _myPublicKeyBase64 = storedPub;
      debugPrint('🔑 Key pair loaded from secure storage');
    } else {
      // ✅ Generate new key pair and extract bytes via async methods
      final kp        = await _x25519.newKeyPair();
      final privBytes = await kp.extractPrivateKeyBytes();   // ← replaces .d
      final pubKey    = await kp.extractPublicKey() as SimplePublicKey;
      final pubBase64 = base64Encode(pubKey.bytes);

      await _secureStorage.write(key: _kPriv, value: base64Encode(privBytes));
      await _secureStorage.write(key: _kPub,  value: pubBase64);

      _myKeyPair         = kp;
      _myPublicKeyBase64 = pubBase64;
      debugPrint('🔑 New X25519 key pair generated');
    }
  }

  Future<String?> _fetchPeerKey(String peerUsername) async {
    if (_peerKeyCache.containsKey(peerUsername)) {
      return _peerKeyCache[peerUsername];
    }
    try {
      final key = await _restApiService
          .getUserPublicKey(peerUsername)
          .timeout(const Duration(seconds: 5)); // ← never block the listener
      if (key != null) _peerKeyCache[peerUsername] = key;
      return key;
    } catch (e) {
      debugPrint('⚠️ _fetchPeerKey timeout/error for $peerUsername: $e');
      return null; // fall through → message delivered as-is
    }
  }

  Future<SecretKey> _aesKeyFor(String peerPublicKeyBase64) async {
    if (_aesKeyCache.containsKey(peerPublicKeyBase64)) {
      return _aesKeyCache[peerPublicKeyBase64]!;
    }

    final peerPub = SimplePublicKey(
      base64Decode(peerPublicKeyBase64),
      type: KeyPairType.x25519,
    );
    final rawShared = await _x25519.sharedSecretKey(
      keyPair: _myKeyPair!,
      remotePublicKey: peerPub,
    );
    final aesKey = SecretKey(await rawShared.extractBytes());
    _aesKeyCache[peerPublicKeyBase64] = aesKey;
    return aesKey;
  }
}