import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/models/app_user.dart';
import 'package:pp_11_01/src/pages/groups_page.dart';
import 'package:pp_11_01/src/pages/login_page.dart';
import 'package:pp_11_01/src/pages/reports_page.dart';
import 'package:pp_11_01/src/pages/settings_page.dart';
import 'package:pp_11_01/src/pages/teachers_page.dart';

class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  late AppUser _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _refreshUser() async {
    _user = await AppDatabase.instance.getUserById(_user.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      GroupsPage(user: _user),
      const ReportsPage(),
      SettingsPage(user: _user, onChanged: _refreshUser),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Главная (${_user.role == 'admin' ? 'Администратор' : 'Учитель'})'),
        actions: [
          if (_user.role == 'admin')
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TeachersPage()),
                );
              },
              label: const Text('Учителя'),
              icon: const Icon(Icons.manage_accounts),
            ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            label: const Text('Выйти'),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.groups), label: 'Группы'),
          NavigationDestination(icon: Icon(Icons.print), label: 'Отчеты'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Настройки'),
        ],
      ),
    );
  }
}
