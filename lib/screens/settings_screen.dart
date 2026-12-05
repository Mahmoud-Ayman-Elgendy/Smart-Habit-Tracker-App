import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: context.read<SettingsProvider>().userName,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final habits = context.watch<HabitProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildAccountCard(auth, habits),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: const Text('Saved with SharedPreferences'),
              value: settings.darkMode,
              onChanged: settings.setDarkMode,
            ),
            const Divider(),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (!(_formKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      await settings.setUserName(_nameCtrl.text.trim());
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Name saved')),
                      );
                    },
                    child: const Text('Save name'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(AuthProvider auth, HabitProvider habits) {
    final nav = Navigator.of(context);

    if (!auth.available) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.cloud_off),
          title: Text('Local mode'),
          subtitle: Text('Firebase is not configured. Data is saved on this '
              'device only (SQLite).'),
        ),
      );
    }

    if (auth.loggedIn) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(auth.displayName.isEmpty
                    ? 'Account'
                    : auth.displayName),
                subtitle: Text(auth.email),
              ),
              if (habits.syncError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(habits.syncError!,
                      style: const TextStyle(color: Colors.red)),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: habits.syncing ? null : habits.sync,
                      icon: habits.syncing
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync),
                      label: const Text('Sync now'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await auth.signOut();
                        nav.popUntil((r) => r.isFirst);
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign out'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // guest
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person_off_outlined),
        title: const Text('Guest mode'),
        subtitle: const Text('Sign in to back up your habits to the cloud.'),
        trailing: FilledButton(
          onPressed: () {
            auth.exitGuest();
            nav.popUntil((r) => r.isFirst);
          },
          child: const Text('Sign in'),
        ),
      ),
    );
  }
}
