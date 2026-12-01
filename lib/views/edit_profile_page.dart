import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import '../models/user_model.dart';
import '../widgets/user_avatar.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _name = TextEditingController(text: _u?.fullName ?? '');
  late final _username = TextEditingController(text: _u?.username ?? '');
  late final _gender = TextEditingController(text: _u?.gender ?? '');
  late final _civil = TextEditingController(text: _u?.civilStatus ?? '');
  late final _birth = TextEditingController(text: _u?.birthdate ?? '');
  late String _avatar = _u?.avatar ?? 'avatar1';

  UserModel? get _u => AuthController.instance.currentUser;

  @override
  void dispose() {
    for (final c in [_name, _username, _gender, _civil, _birth]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_birth.text) ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      setState(() {
        _birth.text =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save() async {
    final err = await AuthController.instance.updateProfile(
      fullName: _name.text,
      username: _username.text,
      civilStatus: _civil.text,
      gender: _gender.text,
      birthdate: _birth.text,
      avatar: _avatar,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(err ?? 'Profile updated')));
    if (err == null) Navigator.pop(context);
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {bool readOnly = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [
          IconButton(icon: const Icon(Icons.check), tooltip: 'Save', onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Avatar',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.green700)),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < UserAvatar.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Semantics(
                    button: true,
                    selected: _avatar == UserAvatar.options[i],
                    label: 'Avatar ${i + 1}',
                    child: InkResponse(
                      onTap: () => setState(() => _avatar = UserAvatar.options[i]),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _avatar == UserAvatar.options[i]
                                ? AppColors.green800
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: UserAvatar(avatar: UserAvatar.options[i], radius: 28),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _field(_name, 'Full name', Icons.person),
          _field(_username, 'Username', Icons.account_circle),
          _field(_gender, 'Gender', Icons.person_outline),
          _field(_civil, 'Civil status', Icons.people_outline),
          _field(_birth, 'Birthdate', Icons.calendar_today, readOnly: true, onTap: _pickDate),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('Save changes')),
        ],
      ),
    );
  }
}
