import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import '../models/user_model.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/user_avatar.dart';

/// Settings > Account. Shows your profile; tap Edit to change it.
/// This is the ONLY place where the profile can be edited.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _birth = TextEditingController();
  String _gender = '';
  String _avatar = 'avatar1';
  bool _editing = false;

  UserModel? get _u => AuthController.instance.currentUser;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _birth]) {
      c.dispose();
    }
    super.dispose();
  }

  void _startEdit() {
    final u = _u;
    _first.text = u?.firstName ?? '';
    _last.text = u?.lastName ?? '';
    _email.text = u?.email.isNotEmpty == true ? u!.email : (u?.username ?? '');
    _birth.text = u?.birthdate ?? '';
    _gender = u?.gender ?? '';
    _avatar = u?.avatar ?? 'avatar1';
    setState(() => _editing = true);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_birth.text) ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _birth.text = dateText(d));
  }

  Future<void> _save() async {
    final err = await AuthController.instance.updateProfile(
      firstName: _first.text,
      lastName: _last.text,
      email: _email.text,
      gender: _gender,
      birthdate: _birth.text,
      avatar: _avatar,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(err ?? 'Profile updated')));
    if (err == null) setState(() => _editing = false);
  }

  Widget _info(IconData icon, String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Icon(icon, color: AppColors.green600),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.green900)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(value.isEmpty ? '—' : value,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.green700)),
            ),
          ],
        ),
      );

  Widget _viewBody(UserModel? u) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(child: UserAvatar(avatar: u?.avatar ?? 'avatar1', radius: 44)),
        const SizedBox(height: 12),
        Text(u?.fullName ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.green800)),
        const SizedBox(height: 18),
        _info(Icons.badge_outlined, 'First name', u?.firstName ?? ''),
        _info(Icons.badge_outlined, 'Last name', u?.lastName ?? ''),
        _info(Icons.mail_outline, 'Email',
            (u?.email.isNotEmpty == true ? u!.email : u?.username) ?? ''),
        _info(Icons.person_outline, 'Gender', u?.gender ?? ''),
        _info(Icons.cake_outlined, 'Birthday', u?.birthdate ?? ''),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _startEdit,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit profile'),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {bool readOnly = false, VoidCallback? onTap, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: type,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }

  Widget _editBody() {
    return ListView(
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
        _field(_first, 'First name', Icons.badge_outlined),
        _field(_last, 'Last name', Icons.badge_outlined),
        _field(_email, 'Email address', Icons.mail_outline,
            type: TextInputType.emailAddress),
        _field(_birth, 'Birthday', Icons.cake_outlined,
            readOnly: true, onTap: _pickDate),
        GenderPicker(value: _gender, onChanged: (g) => setState(() => _gender = g)),
        const SizedBox(height: 22),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
        const SizedBox(height: 10),
        OutlinedButton(
            onPressed: () => setState(() => _editing = false),
            child: const Text('Cancel')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _editing = false); // Back closes the form first
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing ? 'Edit profile' : 'Account'),
          actions: [
            if (!_editing)
              IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit profile',
                  onPressed: _startEdit),
          ],
        ),
        body: ListenableBuilder(
          listenable: AuthController.instance,
          builder: (context, _) =>
              _editing ? _editBody() : _viewBody(AuthController.instance.currentUser),
        ),
      ),
    );
  }
}
