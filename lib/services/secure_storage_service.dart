import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cryptography/cryptography.dart';

class SecureStorageService {
  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  static const String pinKey = 'vault_pin';
  static const String pinHashKey = 'vault_pin_hash';
  static const String secretKeyName = 'vault_pin_secret';
  static const String biometricKey = 'biometric_enabled';
  static const String recoveryHashKey = 'vault_recovery_hash';

  static List<int> generateSecret() {
    final random = Random.secure();
    return List<int>.generate(
      32,
          (_) => random.nextInt(256),
    );
  }

  static Future<String> createPinHash(
      String pin,
      List<int> secret,
      ) async {
    final hmac = Hmac.sha256();

    final mac = await hmac.calculateMac(
      utf8.encode(pin),
      secretKey: SecretKey(secret),
    );

    return base64Encode(mac.bytes);
  }

  static Future<void> savePin(String pin) async {
    final secret = generateSecret();
    final pinHash = await createPinHash(pin, secret);

    await storage.write(
      key: secretKeyName,
      value: base64Encode(secret),
    );

    await storage.write(
      key: pinHashKey,
      value: pinHash,
    );

    await storage.delete(key: pinKey);
  }

  static Future<bool> hasPin() async {
    final savedHash = await storage.read(key: pinHashKey);
    final oldPin = await storage.read(key: pinKey);

    return savedHash != null || oldPin != null;
  }

  static Future<bool> verifyPin(String enteredPin) async {
    final savedHash = await storage.read(key: pinHashKey);
    final savedSecret = await storage.read(key: secretKeyName);

    if (savedHash == null || savedSecret == null) {
      final oldPin = await storage.read(key: pinKey);

      if (oldPin == null || oldPin != enteredPin) {
        return false;
      }

      await savePin(enteredPin);
      return true;
    }

    final secret = base64Decode(savedSecret);

    final enteredHash = await createPinHash(
      enteredPin,
      secret,
    );

    return enteredHash == savedHash;
  }

  // Generate and save a one-time recovery key.
  static Future<String> saveRecoveryKey() async {
    final randomBytes = generateSecret();

    final recoveryKey = base64UrlEncode(randomBytes)
        .replaceAll('=', '');

    final digest = await Sha256().hash(
      utf8.encode(recoveryKey),
    );

    await storage.write(
      key: recoveryHashKey,
      value: base64Encode(digest.bytes),
    );

    return recoveryKey;
  }

  // Check whether a recovery key has already been created.
  static Future<bool> hasRecoveryKey() async {
    final value = await storage.read(
      key: recoveryHashKey,
    );

    return value != null;
  }

  // Verify the recovery key entered by the user.
  static Future<bool> verifyRecoveryKey(
      String enteredKey,
      ) async {
    final savedHash = await storage.read(
      key: recoveryHashKey,
    );

    if (savedHash == null) {
      return false;
    }

    final digest = await Sha256().hash(
      utf8.encode(enteredKey.trim()),
    );

    final enteredHash = base64Encode(digest.bytes);

    return enteredHash == savedHash;
  }

  static Future<void> saveBiometric(bool enabled) async {
    await storage.write(
      key: biometricKey,
      value: enabled.toString(),
    );
  }

  static Future<bool> getBiometric() async {
    final value = await storage.read(key: biometricKey);
    return value == 'true';
  }
}