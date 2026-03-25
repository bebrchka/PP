import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/models/app_user.dart';
import 'package:pp_11_01/src/models/school_group.dart';
import 'package:pp_11_01/src/pages/group_students_page.dart';

class GroupsPage extends StatefulWidget {
  final AppUser user;
  const GroupsPage({super.key, required this.user});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  late Future<List<SchoolGroup>> _groupsFuture;

  @override
  void initState() {
    super.initState();
    _groupsFuture = AppDatabase.instance.getGroups();
  }

  void _reload() {
    setState(() => _groupsFuture = AppDatabase.instance.getGroups());
  }

  Future<void> _showGroupDialog([SchoolGroup? group]) async {
    final name = TextEditingController(text: group?.name ?? '');
    final desc = TextEditingController(text: group?.description ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(group == null ? 'Создать группу' : 'Редактировать группу'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Название')),
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'Описание')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              try {
                if (group == null) {
                  await AppDatabase.instance.addGroup(name.text, desc.text);
                } else {
                  await AppDatabase.instance.updateGroup(group.id, name.text, desc.text);
                }
                if (!mounted) return;
                Navigator.of(context).pop();
                _reload();
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Название группы должно быть уникальным')),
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
        onPressed: () => _showGroupDialog(),
        icon: const Icon(Icons.group_add),
        label: const Text('Создать группу'),
      ),
      body: FutureBuilder<List<SchoolGroup>>(
        future: _groupsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final groups = snapshot.data!;
          if (groups.isEmpty) return const Center(child: Text('Создайте первую группу'));
          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, i) {
              final group = groups[i];
              return ListTile(
                title: Text(group.name),
                subtitle: Text(group.description),
                onTap: () async {
                  await Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => GroupStudentsPage(group: group)));
                  _reload();
                },
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      onPressed: () => _showGroupDialog(group),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () async {
                        await AppDatabase.instance.deleteGroup(group.id);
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
