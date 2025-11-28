import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

class UserRepository {
  Future<int> createUser(String login, String password) async {
    final db = await AppDatabase.database;
    return db.insert(
      'users',
      {'login': login, 'password': password},
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Map<String, Object?>?> getUser(String login, String password) async {
    final db = await AppDatabase.database;
    final res = await db.query(
      'users',
      where: 'login = ? AND password = ?',
      whereArgs: [login, password],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return res.first;
  }

  Future<int> deleteUser(String login, String password) async {
    final db = await AppDatabase.database;
    return db.delete(
      'users',
      where: 'login = ? AND password = ?',
      whereArgs: [login, password],
    );
  }
}
