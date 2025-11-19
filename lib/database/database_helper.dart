import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('users.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const uniqueText = 'TEXT NOT NULL UNIQUE';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        username $uniqueText,
        password $textType,
        profile_image TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN profile_image TEXT');
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>> registerUser(
    String username,
    String password,
  ) async {
    final db = await instance.database;

    final existingUser = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (existingUser.isNotEmpty) {
      return {'success': false, 'message': 'Username sudah terdaftar'};
    }

    final hashedPassword = _hashPassword(password);

    try {
      await db.insert('users', {
        'username': username,
        'password': hashedPassword,
        'profile_image': null,
        'created_at': DateTime.now().toIso8601String(),
      });

      return {'success': true, 'message': 'Registrasi berhasil'};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Map<String, dynamic>> loginUser(
    String username,
    String password,
  ) async {
    final db = await instance.database;

    final hashedPassword = _hashPassword(password);

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashedPassword],
    );

    if (result.isNotEmpty) {
      return {
        'success': true,
        'message': 'Login berhasil',
        'user': result.first,
      };
    } else {
      return {'success': false, 'message': 'Username atau password salah'};
    }
  }

  // Update profile image
  Future<int> updateProfileImage(int userId, String imagePath) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {'profile_image': imagePath},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Get user by ID
  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  // Update username
  Future<Map<String, dynamic>> updateUsername(
    int userId,
    String newUsername,
  ) async {
    final db = await instance.database;

    final existingUser = await db.query(
      'users',
      where: 'username = ? AND id != ?',
      whereArgs: [newUsername, userId],
    );

    if (existingUser.isNotEmpty) {
      return {'success': false, 'message': 'Username sudah digunakan'};
    }

    try {
      await db.update(
        'users',
        {'username': newUsername},
        where: 'id = ?',
        whereArgs: [userId],
      );

      return {'success': true, 'message': 'Username berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
