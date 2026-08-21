import 'package:flutter/material.dart';
import '../models/contact.dart';
import 'contact_avatar.dart';

/// Minimal list tile matching the reference UI: avatar + name + one or
/// two subtitle lines + a trailing widget (chevron or star). Used by
/// the Home, Favorites, and Search screens so they all look consistent.
class ContactListTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;
  final List<String> subtitleLines;
  final Widget? trailing;

  const ContactListTile({
    super.key,
    required this.contact,
    required this.onTap,
    required this.subtitleLines,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              ContactAvatar(name: contact.name),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (final line in subtitleLines)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
