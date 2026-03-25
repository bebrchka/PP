import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/models/app_user.dart';

class SettingsPage extends StatefulWidget {
  final AppUser user;
  final Future<void> Function() onChanged;
  const SettingsPage({super.key, required this.user, required this.onChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _login;
  late final TextEditingController _password;

  @override
  void initState() {
    super.initState();
    _login = TextEditingController(text: widget.user.login);
    _password = TextEditingController(text: widget.user.password);
  }

  Future<void> _saveCredentials() async {
    try {
      await AppDatabase.instance.updateOwnCredentials(
        widget.user.id,
        login: _login.text,
        password: _password.text,
      );
      await widget.onChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Логин и пароль обновлены')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ошибка сохранения (логин уже используется)')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Пользователь: ${widget.user.fullName}'),
          const SizedBox(height: 8),
          Text('Роль: ${widget.user.role == 'admin' ? 'Администратор' : 'Учитель'}'),
          const Divider(height: 24),
          const Text('Смена логина и пароля'),
          const SizedBox(height: 8),
          TextField(controller: _login, decoration: const InputDecoration(labelText: 'Новый логин')),
          TextField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Новый пароль'),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saveCredentials, child: const Text('Сохранить')),
        ],
      ),
    );
  }
}
