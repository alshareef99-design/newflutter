import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDB('notifications.db');
      return _database!;
    } catch (e) {
      _database = await openDatabase(inMemoryDatabasePath);
      await _createDB(_database!, 1);
      return _database!;
    }
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getApplicationDocumentsDirectory();
      final path = join(dbPath.path, filePath);
      return await openDatabase(path, version: 1, onCreate: _createDB);
    } catch (e) {
      final tempDir = await getTemporaryDirectory();
      final path = join(tempDir.path, filePath);
      return await openDatabase(path, version: 1, onCreate: _createDB);
    }
  }
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notifications (
        name TEXT PRIMARY KEY,
        owner TEXT,
        subject TEXT,
        type TEXT,
        documentType TEXT,
        documentName TEXT,
        creation TEXT,
        isRead INTEGER DEFAULT 0
      )
    ''');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}