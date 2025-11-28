import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

class NoteRepository {
  Future<int> createNote({
    required int userId,
    required String filePath,
    required String createdAt,
    String? transcript,
  }) async {
    final db = await AppDatabase.database;
    return db.insert('notes', {
      'user_id': userId,
      'file_path': filePath,
      'created_at': createdAt,
      'transcript': transcript,
    });
  }

  Future<List<Map<String, Object?>>> getNotesByUser(int userId) async {
    final db = await AppDatabase.database;
    return db.query(
      'notes',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateTranscript({
    required int id,
    required String transcript,
  }) async {
    final db = await AppDatabase.database;
    return db.update(
      'notes',
      {'transcript': transcript},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await AppDatabase.database;
    return db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
