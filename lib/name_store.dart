import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract interface class NameStore {
  Future<void> saveName(String name);
  Future<String?> latestName();
}

class SqliteNameStore implements NameStore {
  Database? _database;

  Future<Database> _open() async {
    if (_database != null) return _database!;

    final directory = await getDatabasesPath();
    _database = await openDatabase(
      p.join(directory, 'participants.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE participants (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<void> saveName(String name) async {
    final cleanedName = name.trim();
    if (cleanedName.isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
    final db = await _open();
    await db.insert('participants', {'name': cleanedName});
  }

  @override
  Future<String?> latestName() async {
    final db = await _open();
    final rows = await db.query(
      'participants',
      columns: ['name'],
      orderBy: 'id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['name'] as String;
  }
}
