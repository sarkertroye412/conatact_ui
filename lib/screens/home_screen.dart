import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/contact.dart';
import '../widgets/app_drawer.dart';
import '../widgets/contact_list_tile.dart';
import 'contact_details_screen.dart';
import 'contact_form_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    if (mounted) setState(() => _loading = true);
    final contacts = await DatabaseHelper.instance.getContacts();
    if (!mounted) return;
    setState(() {
      _contacts = contacts;
      _loading = false;
    });
  }

  Future<void> _openForm() async {
    final result = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => const ContactFormScreen()),
    );
    if (result != null) _loadContacts();
  }

  Future<void> _openDetails(Contact contact) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactDetailsScreen(contact: contact)),
    );
    // Always refresh: details screen may have edited/deleted/favorited.
    _loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(onContactsChanged: _loadContacts),
      appBar: AppBar(
        title: const Text('My Contacts', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'refresh') _loadContacts();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'refresh', child: Text('Refresh')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _contacts.isEmpty
                ? _EmptyState(onAdd: _openForm)
                : RefreshIndicator(
                    onRefresh: _loadContacts,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: _contacts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final contact = _contacts[index];
                        return ContactListTile(
                          contact: contact,
                          onTap: () => _openDetails(contact),
                          subtitleLines: [contact.email, contact.phone],
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts_outlined, size: 88, color: Colors.grey.shade400),
            const SizedBox(height: 18),
            const Text(
              'No contacts yet',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 7),
            Text(
              'Add your first contact by tapping the + button below.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add Contact'),
            ),
          ],
        ),
      ),
    );
  }
}
