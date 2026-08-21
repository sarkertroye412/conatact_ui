import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';

class SqliteDatabaseHelper {
  SqliteDatabaseHelper._();

  static final SqliteDatabaseHelper instance = SqliteDatabaseHelper._();
  static Database? _database;

  static const String _dbName = 'contact_manager.db';
  static const String tableContacts = 'contacts';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, _dbName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableContacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT NOT NULL,
            address TEXT NOT NULL,
            isFavorite INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return db.insert(
      tableContacts,
      contact.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Contact>> getContacts({String search = '', bool favoritesOnly = false}) async {
    final db = await database;

    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (search.trim().isNotEmpty) {
      whereParts.add('LOWER(name) LIKE ?');
      whereArgs.add('%${search.trim().toLowerCase()}%');
    }

    if (favoritesOnly) {
      whereParts.add('isFavorite = 1');
    }

    final rows = await db.query(
      tableContacts,
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return rows.map(Contact.fromMap).toList();
  }

  Future<int> updateContact(Contact contact) async {
    if (contact.id == null) {
      throw ArgumentError('Contact ID is required for update.');
    }

    final db = await database;
    final data = contact.toMap()..remove('id');

    return db.update(
      tableContacts,
      data,
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return db.delete(
      tableContacts,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleFavorite(Contact contact) async {
    if (contact.id == null) {
      throw ArgumentError('Contact ID is required to toggle favorite.');
    }

    final db = await database;
    return db.update(
      tableContacts,
      {'isFavorite': contact.isFavorite ? 0 : 1},
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }
}
