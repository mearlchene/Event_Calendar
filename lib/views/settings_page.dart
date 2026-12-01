import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/backup_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/app_colors.dart';
import '../widgets/logout.dart';
import 'account_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _heading(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(
      t.toUpperCase(),
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
        color: AppColors.green700,
      ),
    ),
  );

  Widget _group(List<Widget> children) => Material(
    color: AppColors.green50,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );

  Future<void> _export(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: BackupController.export()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Backup copied. Paste it into a note or message to keep it.',
        ),
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (done == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Backup imported')));
    }
  }

  Future<void> _setDarkMode(
    BuildContext context,
    SettingsController settings,
    bool enabled,
  ) async {
    try {
      await settings.setDarkMode(enabled);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the appearance setting. Please retry.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: SettingsController.instance,
        builder: (context, _) {
          final s = SettingsController.instance;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _heading('Account'),
              _group([
                ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: AppColors.green600,
                  ),
                  title: const Text('Account'),
                  subtitle: const Text('View and edit your profile'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AccountPage()),
                  ),
                ),
              ]),
              _heading('Appearance'),
              _group([
                SwitchListTile(
                  secondary: const Icon(
                    Icons.dark_mode_outlined,
                    color: AppColors.green600,
                  ),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Use a darker app theme'),
                  value: s.darkMode,
                  onChanged: (enabled) => _setDarkMode(context, s, enabled),
                ),
              ]),
              _heading('Notifications'),
              _group([
                SwitchListTile(
                  secondary: const Icon(
                    Icons.checklist,
                    color: AppColors.green600,
                  ),
                  title: const Text('Task reminders'),
                  subtitle: const Text('For tasks with Notify me on'),
                  value: s.taskReminders,
                  onChanged: s.setTaskReminders,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.event, color: AppColors.green600),
                  title: const Text('Event and attendance alerts'),
                  value: s.eventAlerts,
                  onChanged: s.setEventAlerts,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.timer_outlined,
                    color: AppColors.green600,
                  ),
                  title: const Text('Remind me before'),
                  trailing: PopupMenuButton<int>(
                    tooltip: 'Choose how early to be reminded',
                    onSelected: s.setRemindBefore,
                    itemBuilder: (_) => [
                      for (final e in SettingsController.leadOptions.entries)
                        PopupMenuItem<int>(value: e.key, child: Text(e.value)),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s.leadLabel),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                ),
              ]),
              Padding(
                padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Reminders appear in the Notifications screen inside the app.',
                  style: TextStyle(fontSize: 12, color: AppColors.green700),
                ),
              ),
              _heading('Data'),
              _group([
                ListTile(
                  leading: const Icon(
                    Icons.upload_file,
                    color: AppColors.green600,
                  ),
                  title: const Text('Export backup'),
                  subtitle: const Text('Copies your data as text'),
                  onTap: () => _export(context),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.download,
                    color: AppColors.green600,
                  ),
                  title: const Text('Import backup'),
                  subtitle: const Text('Paste a backup to restore it'),
                  onTap: () => _import(context),
                ),
              ]),
              _heading('Session'),
              _group([
                ListTile(
                  leading: const Icon(Icons.logout, color: Color(0xFFC62828)),
                  title: const Text(
                    'Log out',
                    style: TextStyle(color: Color(0xFFC62828)),
                  ),
                  onTap: () => confirmLogout(context),
                ),
              ]),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'YFC RiseHub · version 1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.green700),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final err = await BackupController.import(_c.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import backup'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This replaces your current tasks, events, attendance and categories.',
            style: TextStyle(color: AppColors.green700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'Paste the backup here',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _go, child: const Text('Import')),
      ],
    );
  }
}
