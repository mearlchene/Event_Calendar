import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../widgets/logout.dart';
import '../widgets/user_avatar.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _stat(String n, String label) => Expanded(
        child: Column(
          children: [
            Text(n,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.green900)),
            Text(label, style: TextStyle(fontSize: 12, color: AppColors.green700)),
          ],
        ),
      );

  Widget _info(IconData icon, String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Icon(icon, color: AppColors.green600),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.green900))),
            Text(value.isEmpty ? '—' : value,
                style: TextStyle(color: AppColors.green700)),
          ],
        ),
      );

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          AuthController.instance,
          TaskController.instance,
          EventController.instance,
          CategoryController.instance,
        ]),
        builder: (context, _) {
          final u = AuthController.instance.currentUser;
          final done = TaskController.instance.tasks.where((t) => t.done).length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(child: UserAvatar(avatar: u?.avatar ?? 'avatar1', radius: 44)),
              const SizedBox(height: 12),
              Text(u?.fullName ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.green800)),
              Text('YFC member',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.green700)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                    color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    _stat('$done', 'Tasks done'),
                    _stat('${EventController.instance.myHeld.length}', 'Events held'),
                    _stat('${CategoryController.instance.names.length}', 'Categories'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _info(Icons.mail_outline, 'Email',
                  (u?.email.isNotEmpty == true ? u!.email : u?.username) ?? ''),
              _info(Icons.person_outline, 'Gender', u?.gender ?? ''),
              _info(Icons.cake_outlined, 'Birthday', u?.birthdate ?? ''),
              const SizedBox(height: 12),
              FilledButton.icon(
                  onPressed: () => _open(context, const SettingsPage()),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Settings')),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFC62828),
                  side: const BorderSide(color: Color(0xFFC62828), width: 2),
                ),
                onPressed: () => confirmLogout(context),
                child: const Text('Log out'),
              ),
            ],
          );
        },
      ),
    );
  }
}
