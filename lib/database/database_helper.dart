import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;
  
  static int _nextId = 1;
  static final List<Contact> _contacts = [];

  static const String _dbName = 'contact_manager.db';
  static const String tableContacts = 'contacts';

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Use memory database on web');
    }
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
    if (kIsWeb) {
      final newContact = Contact(
        id: _nextId++,
        name: contact.name,
        phone: contact.phone,
        email: contact.email,
        address: contact.address,
        isFavorite: contact.isFavorite,
      );
      _contacts.add(newContact);
      return newContact.id!;
    }
    
    final db = await database;
    return db.insert(
      tableContacts,
      contact.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Contact>> getContacts({String search = '', bool favoritesOnly = false}) async {
    if (kIsWeb) {
      var results = _contacts.toList();
      if (search.trim().isNotEmpty) {
        results = results.where((c) => c.name.toLowerCase().contains(search.trim().toLowerCase())).toList();
      }
      if (favoritesOnly) {
        results = results.where((c) => c.isFavorite).toList();
      }
      results.sort((a, b) => a.name.compareTo(b.name));
      return results;
    }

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

    if (kIsWeb) {
      final index = _contacts.indexWhere((c) => c.id == contact.id);
      if (index != -1) {
        _contacts[index] = contact;
        return 1;
      }
      return 0;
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
    if (kIsWeb) {
      final index = _contacts.indexWhere((c) => c.id == id);
      if (index != -1) {
        _contacts.removeAt(index);
        return 1;
      }
      return 0;
    }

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

    if (kIsWeb) {
      final index = _contacts.indexWhere((c) => c.id == contact.id);
      if (index != -1) {
        _contacts[index] = contact.copyWith(isFavorite: !contact.isFavorite);
        return 1;
      }
      return 0;
    }

    final db = await database;
    final updatedContact = contact.copyWith(isFavorite: !contact.isFavorite);
    final data = updatedContact.toMap()..remove('id');

    return db.update(
      tableContacts,
      data,
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }
}
