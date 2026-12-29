import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:cryptography/cryptography.dart';

import 'secure_storage_service.dart';

class DatabaseService {
  static Database? _database;

  static const String _encryptionKeyName =
      'vault_notes_encryption_key';

  static final AesGcm _algorithm =
  AesGcm.with256bits();

  // Get or create encryption key.
  static Future<List<int>> _getEncryptionKey({
    required bool createIfMissing,
  }) async {
    final storage = SecureStorageService.storage;

    final savedKey = await storage.read(
      key: _encryptionKeyName,
    );

    if (savedKey != null) {
      return base64Decode(savedKey);
    }

    if (!createIfMissing) {
      throw Exception('Encryption key is missing.');
    }

    final random = Random.secure();

    final key = List<int>.generate(
      32,
          (_) => random.nextInt(256),
    );

    await storage.write(
      key: _encryptionKeyName,
      value: base64Encode(key),
    );

    return key;
  }

  // Encrypt note information.
  static Future<String> _encryptPayload(
      Map<String, dynamic> payload,
      ) async {
    final key = await _getEncryptionKey(
      createIfMissing: true,
    );

    final secretKey = SecretKey(key);
    final nonce = _algorithm.newNonce();

    final encrypted = await _algorithm.encrypt(
      utf8.encode(jsonEncode(payload)),
      secretKey: secretKey,
      nonce: nonce,
    );

    return jsonEncode({
      'nonce': base64Encode(encrypted.nonce),
      'cipherText': base64Encode(encrypted.cipherText),
      'mac': base64Encode(encrypted.mac.bytes),
    });
  }

  // Decrypt note information.
  static Future<Map<String, dynamic>> _decryptPayload(
      String encryptedData,
      ) async {
    final key = await _getEncryptionKey(
      createIfMissing: false,
    );

    final data = jsonDecode(encryptedData);

    final secretBox = SecretBox(
      base64Decode(data['cipherText']),
      nonce: base64Decode(data['nonce']),
      mac: Mac(base64Decode(data['mac'])),
    );

    final decrypted = await _algorithm.decrypt(
      secretBox,
      secretKey: SecretKey(key),
    );

    return Map<String, dynamic>.from(
      jsonDecode(utf8.decode(decrypted)),
    );
  }

  // Convert database row into readable note.
  static Future<Map<String, dynamic>> _decodeRow(
      Map<String, dynamic> row,
      ) async {
    final result = Map<String, dynamic>.from(row);

    final encryptedData = row['encryptedData'];

    if (encryptedData != null) {
      final note = await _decryptPayload(
        encryptedData,
      );

      result.addAll(note);
    }

    return result;
  }

  // Database connection.
  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'secure_vault.db');

    _database = await openDatabase(
      path,
      version: 2,

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            details TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            encryptedData TEXT
          )
        ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE notes ADD COLUMN encryptedData TEXT',
          );

          // Preserve and encrypt existing notes.
          final oldNotes = await db.query('notes');

          for (final note in oldNotes) {
            final payload = {
              'title': note['title'],
              'category': note['category'],
              'details': note['details'],
            };

            final encrypted =
            await _encryptPayload(payload);

            await db.update(
              'notes',
              {
                'title': '',
                'category': '',
                'details': '',
                'encryptedData': encrypted,
              },
              where: 'id = ?',
              whereArgs: [note['id']],
            );
          }
        }
      },
    );

    return _database!;
  }

  // Add a new encrypted note.
  static Future<int> insertNote(
      Map<String, dynamic> note,
      ) async {
    final db = await database;

    final encrypted = await _encryptPayload({
      'title': note['title'],
      'category': note['category'],
      'details': note['details'],
    });

    return await db.insert('notes', {
      'title': '',
      'category': '',
      'details': '',
      'createdAt': note['createdAt'],
      'encryptedData': encrypted,
    });
  }

  // Restore notes from backup.
  // Existing notes will not be deleted.
  static Future<int> restoreNotes(
      List<Map<String, dynamic>> notes,
      ) async {
    final db = await database;

    final batch = db.batch();

    for (final note in notes) {
      final encrypted = await _encryptPayload({
        'title': note['title']?.toString() ?? '',
        'category': note['category']?.toString() ?? '',
        'details': note['details']?.toString() ?? '',
      });

      batch.insert('notes', {
        'title': '',
        'category': '',
        'details': '',
        'createdAt': note['createdAt']?.toString() ??
            DateTime.now().toIso8601String(),
        'encryptedData': encrypted,
      });
    }

    await batch.commit(noResult: true);

    return notes.length;
  }

  // Get all notes in readable form.
  static Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;

    final rows = await db.query(
      'notes',
      orderBy: 'id DESC',
    );

    final notes = <Map<String, dynamic>>[];

    for (final row in rows) {
      notes.add(await _decodeRow(row));
    }

    return notes;
  }

  // Update an existing encrypted note.
  static Future<int> updateNote(
      int id,
      Map<String, dynamic> note,
      ) async {
    final db = await database;

    final encrypted = await _encryptPayload({
      'title': note['title'],
      'category': note['category'],
      'details': note['details'],
    });

    return await db.update(
      'notes',
      {
        'title': '',
        'category': '',
        'details': '',
        'createdAt': note['createdAt'],
        'encryptedData': encrypted,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a note.
  static Future<int> deleteNote(int id) async {
    final db = await database;

    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Search decrypted notes.
  static Future<List<Map<String, dynamic>>> searchNotes(
      String query,
      ) async {
    final notes = await getNotes();

    final searchText = query.toLowerCase();

    if (searchText.isEmpty) {
      return notes;
    }

    return notes.where((note) {
      final title =
      (note['title'] ?? '').toString().toLowerCase();

      final details =
      (note['details'] ?? '').toString().toLowerCase();

      return title.contains(searchText) ||
          details.contains(searchText);
    }).toList();
  }
}