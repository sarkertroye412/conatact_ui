import 'package:flutter/material.dart';
import '../theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeController.instance.themeMode,
          builder: (context, mode, _) {
            final isDark = mode == ThemeMode.dark;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SettingsTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Theme',
                  subtitle: isDark ? 'Dark' : 'Light',
                ),
                _SettingsTile(
                  icon: Icons.brightness_6_outlined,
                  title: 'Change Theme',
                  subtitle: 'Light / Dark',
                  trailing: Switch(
                    value: isDark,
                    onChanged: (value) => ThemeController.instance.toggle(value),
                  ),
                ),
                _SettingsTile(
                  icon: Icons.info_outline,
                  title: 'About App',
                  subtitle: 'Contact Manager',
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Contact Manager',
                      applicationVersion: '1.0.0',
                      children: const [
                        Text('A simple local contact management app built with Flutter and SQLite.'),
                      ],
                    );
                  },
                ),
                const _SettingsTile(
                  icon: Icons.numbers_outlined,
                  title: 'Version',
                  subtitle: '1.0.0',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
