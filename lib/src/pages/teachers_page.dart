import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/models/app_user.dart';

class TeachersPage extends StatefulWidget {
  const TeachersPage({super.key});

  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  late Future<List<AppUser>> _teachersFuture;

  @override
  void initState() {
    super.initState();
    _teachersFuture = AppDatabase.instance.getTeachers();
  }

  void _reload() {
    setState(() => _teachersFuture = AppDatabase.instance.getTeachers());
  }

  Future<void> _showTeacherDialog([AppUser? teacher]) async {
    final fullName = TextEditingController(text: teacher?.fullName ?? '');
    final login = TextEditingController(text: teacher?.login ?? '');
    final password = TextEditingController(text: teacher?.password ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(teacher == null ? 'Добавить учителя' : 'Редактировать учителя'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: fullName, decoration: const InputDecoration(labelText: 'ФИО')),
            TextField(controller: login, decoration: const InputDecoration(labelText: 'Логин')),
            TextField(controller: password, decoration: const InputDecoration(labelText: 'Пароль')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (fullName.text.trim().isEmpty ||
                  login.text.trim().isEmpty ||
                  password.text.trim().isEmpty) {
                return;
              }
              try {
                if (teacher == null) {
                  await AppDatabase.instance.addTeacher(
                    fullName: fullName.text,
                    login: login.text,
                    password: password.text,
                  );
                } else {
                  await AppDatabase.instance.updateTeacher(
                    teacher.id,
                    fullName: fullName.text,
                    login: login.text,
                    password: password.text,
                  );
                }
                if (!mounted) return;
                Navigator.of(context).pop();
                _reload();
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Логин уже занят или данные некорректны')),
                );
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTeacherDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: FutureBuilder<List<AppUser>>(
        future: _teachersFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final teachers = snapshot.data!;
          if (teachers.isEmpty) return const Center(child: Text('Учителей пока нет'));
          return ListView.builder(
            itemCount: teachers.length,
            itemBuilder: (context, i) {
              final teacher = teachers[i];
              return ListTile(
                title: Text(teacher.fullName),
                subtitle: Text('Логин: ${teacher.login} | Пароль: ${teacher.password}'),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      onPressed: () => _showTeacherDialog(teacher),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () async {
                        await AppDatabase.instance.deleteTeacher(teacher.id);
                        _reload();
                      },
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
