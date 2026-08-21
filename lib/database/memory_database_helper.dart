import '../models/contact.dart';

/// In-memory database implementation for web platform
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  
  static int _nextId = 1;
  static final List<Contact> _contacts = [];

  Future<List<Contact>> getContacts({String search = '', bool favoritesOnly = false}) async {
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

  Future<int> insertContact(Contact contact) async {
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

  Future<int> updateContact(Contact contact) async {
    if (contact.id == null) {
      throw ArgumentError('Contact ID is required for update.');
    }

    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      return 1;
    }
    return 0;
  }

  Future<int> deleteContact(int id) async {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index != -1) {
      _contacts.removeAt(index);
      return 1;
    }
    return 0;
  }

  Future<int> toggleFavorite(Contact contact) async {
    if (contact.id == null) {
      throw ArgumentError('Contact ID is required to toggle favorite.');
    }

    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact.copyWith(isFavorite: !contact.isFavorite);
      return 1;
    }
    return 0;
  }
}
