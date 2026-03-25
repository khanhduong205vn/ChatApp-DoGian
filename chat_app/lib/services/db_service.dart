import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

class DBService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'chat_app.db');
    return await openDatabase(
      path,
      version: 2, // Tăng version để kích hoạt onUpgrade
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT,
            isAdmin INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE messages(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            conversationId TEXT,
            sender TEXT,
            content TEXT,
            timestamp INTEGER,
            imagePath TEXT
          )
        ''');
        await db.insert('users', {
          'name': 'Admin',
          'email': 'admin',
          'password': 'admin123',
          'isAdmin': 1,
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final columns = await db.rawQuery("PRAGMA table_info(messages)");
          final hasImagePath = columns.any((col) => col['name'] == 'imagePath');
          if (!hasImagePath) {
            await db.execute('ALTER TABLE messages ADD COLUMN imagePath TEXT');
          }
        }
      },
    );
  }
  static Future<int> insertMessage(Map<String, Object?> message) async {
    final db = await database;
    return await db.insert('messages', message);
  }

  static Future<List<Map<String, Object?>>> getMessages(
    String conversationId,
  ) async {
    final db = await database;
    return await db.query(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
      orderBy: 'timestamp DESC',
    );
  }

  static Future<void> deleteConversation(String conversationId) async {
    final db = await database;
    await db.delete(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
    );
  }

  static Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  static Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  static Future<UserModel?> login(
    String email,
    String password, {
    bool admin = false,
  }) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'email = ? AND password = ? AND isAdmin = ?',
      whereArgs: [email, password, admin ? 1 : 0],
    );
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  // CRUD cho users từ SQLite
  static Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final res = await db.query('users', orderBy: 'id DESC');
    return res.map((map) => UserModel.fromMap(map)).toList();
  }

  static Future<int> updateUser(int id, UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // Thống kê messages
  static Future<int> getMessageCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM messages');
    return result.first['count'] as int;
  }

  static Future<List<Map<String, Object?>>> getAllMessages() async {
    final db = await database;
    return await db.query('messages', orderBy: 'timestamp DESC');
  }

  static Future<int> deleteMessage(int id) async {
    final db = await database;
    return await db.delete('messages', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteAllMessages() async {
    final db = await database;
    return await db.delete('messages');
  }

  static Future<Map<String, int>> getMessageStats() async {
    final db = await database;
    final totalMessages = await getMessageCount();

    // Đếm số cuộc trò chuyện (conversationId duy nhất)
    final conversations = await db.rawQuery(
      'SELECT COUNT(DISTINCT conversationId) as count FROM messages',
    );
    final totalConversations = conversations.first['count'] as int;

    // Đếm số tin nhắn hôm nay
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final todayMessages = await db.rawQuery(
      'SELECT COUNT(*) as count FROM messages WHERE timestamp >= ?',
      [startOfDay.millisecondsSinceEpoch],
    );
    final todayCount = todayMessages.first['count'] as int;

    return {
      'totalMessages': totalMessages,
      'totalConversations': totalConversations,
      'todayMessages': todayCount,
    };
  }
}
