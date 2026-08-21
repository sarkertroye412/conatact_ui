import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/contact.dart';
import '../widgets/contact_avatar.dart';
import '../widgets/delete_confirmation_dialog.dart';
import 'contact_form_screen.dart';

class ContactDetailsScreen extends StatefulWidget {
  final Contact contact;
  const ContactDetailsScreen({super.key, required this.contact});

  @override
  State<ContactDetailsScreen> createState() => _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> {
  late Contact _contact;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: _contact)),
    );
    if (updated != null) setState(() => _contact = updated);
  }

  Future<void> _toggleFavorite() async {
    await DatabaseHelper.instance.toggleFavorite(_contact);
    setState(() => _contact = _contact.copyWith(isFavorite: !_contact.isFavorite));
  }

  Future<void> _delete() async {
    final confirmed = await DeleteConfirmationDialog.show(context, _contact.name);
    if (!confirmed || _contact.id == null) return;

    await DatabaseHelper.instance.deleteContact(_contact.id!);
    if (!mounted) return;
    Navigator.pop(context, 'deleted');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        actions: [
          IconButton(
            tooltip: 'Favorite',
            icon: Icon(
              _contact.isFavorite ? Icons.star : Icons.star_border,
              color: _contact.isFavorite ? Colors.amber.shade700 : null,
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _edit,
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  ContactAvatar(name: _contact.name, radius: 44, fontSize: 30),
                  const SizedBox(height: 14),
                  Text(
                    _contact.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _DetailRow(icon: Icons.phone_outlined, label: 'Mobile', value: _contact.phone),
                  const Divider(height: 1),
                  _DetailRow(icon: Icons.email_outlined, label: 'Email', value: _contact.email),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: _contact.address,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
