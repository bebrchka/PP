import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/models/school_group.dart';
import 'package:pp_11_01/src/models/student.dart';

class GroupStudentsPage extends StatefulWidget {
  final SchoolGroup group;
  const GroupStudentsPage({super.key, required this.group});

  @override
  State<GroupStudentsPage> createState() => _GroupStudentsPageState();
}

class _GroupStudentsPageState extends State<GroupStudentsPage> {
  late Future<List<Student>> _studentsFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = AppDatabase.instance.getStudentsByGroup(widget.group.id);
  }

  void _reload() {
    setState(() => _studentsFuture = AppDatabase.instance.getStudentsByGroup(widget.group.id));
  }

  Future<void> _showStudentDialog([Student? student]) async {
    final fullName = TextEditingController(text: student?.fullName ?? '');
    final childContact = TextEditingController(text: student?.childContact ?? '');
    final parentContact = TextEditingController(text: student?.parentContact ?? '');
    final birthDate = TextEditingController(text: student?.birthDate ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student == null ? 'Добавить школьника' : 'Редактировать школьника'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: fullName, decoration: const InputDecoration(labelText: 'ФИО')),
              TextField(
                controller: childContact,
                decoration: const InputDecoration(labelText: 'Контакты ребенка'),
              ),
              TextField(
                controller: parentContact,
                decoration: const InputDecoration(labelText: 'Контакты родителей'),
              ),
              TextField(
                controller: birthDate,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Дата рождения'),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime(1990),
                    lastDate: DateTime.now(),
                    initialDate: DateTime(2010),
                  );
                  if (date != null) {
                    birthDate.text =
                        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (fullName.text.trim().isEmpty) return;
              if (student == null) {
                await AppDatabase.instance.addStudent(
                  groupId: widget.group.id,
                  fullName: fullName.text,
                  childContact: childContact.text,
                  parentContact: parentContact.text,
                  birthDate: birthDate.text,
                );
              } else {
                await AppDatabase.instance.updateStudent(
                  student.id,
                  fullName: fullName.text,
                  childContact: childContact.text,
                  parentContact: parentContact.text,
                  birthDate: birthDate.text,
                );
              }
              if (!mounted) return;
              Navigator.of(context).pop();
              _reload();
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
      appBar: AppBar(title: Text('Группа: ${widget.group.name}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStudentDialog(),
        icon: const Icon(Icons.person_add),
        label: const Text('Добавить школьника'),
      ),
      body: FutureBuilder<List<Student>>(
        future: _studentsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final students = snapshot.data!;
          if (students.isEmpty) return const Center(child: Text('В группе нет учащихся'));
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, i) {
              final student = students[i];
              return ListTile(
                title: Text(student.fullName),
                subtitle: Text(
                  'ДР: ${student.birthDate}\nРебенок: ${student.childContact}\nРодители: ${student.parentContact}',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      onPressed: () => _showStudentDialog(student),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () async {
                        await AppDatabase.instance.deleteStudent(student.id);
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
