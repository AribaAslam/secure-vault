import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'database_service.dart';

class BackupService {
  static final AesGcm algorithm =
  AesGcm.with256bits();

  static final Pbkdf2 passwordDerivation = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  // EXPORT BACKUP
  static Future<void> exportBackup(
      String password,
      ) async {
    if (password.length < 8) {
      throw Exception(
        'Backup password must be at least 8 characters.',
      );
    }

    final notes = await DatabaseService.getNotes();

    final backupData = jsonEncode({
      'app': 'Secure Vault',
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'notes': notes,
    });

    final random = Random.secure();

    final salt = List<int>.generate(
      16,
          (_) => random.nextInt(256),
    );

    final nonce = algorithm.newNonce();

    final secretKey =
    await passwordDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final encrypted = await algorithm.encrypt(
      utf8.encode(backupData),
      secretKey: secretKey,
      nonce: nonce,
    );

    final backupFileData = {
      'format': 'secure_vault_backup',
      'version': 1,
      'salt': base64Encode(salt),
      'nonce': base64Encode(encrypted.nonce),
      'cipherText': base64Encode(encrypted.cipherText),
      'mac': base64Encode(encrypted.mac.bytes),
    };

    final directory = await getTemporaryDirectory();

    final file = File(
      '${directory.path}/secure_vault_backup.svb',
    );

    await file.writeAsString(
      jsonEncode(backupFileData),
    );

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Secure Vault Encrypted Backup',
      ),
    );
  }
// RESTORE BACKUP
  static Future<List<Map<String, dynamic>>> importBackup(
      String password,
      ) async {
    if (password.length < 8) {
      throw Exception(
        'Please enter a valid backup password.',
      );
    }

    // Select backup file using file_picker 13.4.0.
    final selectedFile = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['svb'],
    );

    if (selectedFile == null) {
      throw Exception('No backup file selected.');
    }

    // Read selected file.
    final bytes = await selectedFile.readAsBytes();

    // Decode backup JSON.
    final backup = jsonDecode(utf8.decode(bytes));

    if (backup['format'] != 'secure_vault_backup' ||
        backup['version'] != 1) {
      throw Exception('Invalid backup file.');
    }

    final salt = base64Decode(backup['salt']);
    final nonce = base64Decode(backup['nonce']);
    final cipherText = base64Decode(backup['cipherText']);
    final mac = base64Decode(backup['mac']);

    // Derive key from backup password.
    final secretKey =
    await passwordDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    // Decrypt backup.
    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: Mac(mac),
    );

    final decrypted = await algorithm.decrypt(
      secretBox,
      secretKey: secretKey,
    );

    final backupData =
    jsonDecode(utf8.decode(decrypted));

    if (backupData['app'] != 'Secure Vault' ||
        backupData['version'] != 1 ||
        backupData['notes'] is! List) {
      throw Exception('Backup data is invalid.');
    }

    return (backupData['notes'] as List)
        .map(
          (note) => Map<String, dynamic>.from(note),
    )
        .toList();
  }
}