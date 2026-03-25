import 'package:path/path.dart' as p;
import 'package:pp_11_01/src/models/app_user.dart';
import 'package:pp_11_01/src/models/school_group.dart';
import 'package:pp_11_01/src/models/student.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    final path = p.join(await getDatabasesPath(), 'school_accounting.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            login TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            role TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE school_groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            description TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            group_id INTEGER NOT NULL,
            full_name TEXT NOT NULL,
            child_contact TEXT,
            parent_contact TEXT,
            birth_date TEXT,
            FOREIGN KEY(group_id) REFERENCES school_groups(id) ON DELETE CASCADE
          )
        ''');
      },
    );
    await _seedAdminIfMissing();
  }

  Database get db => _db!;

  Future<void> _seedAdminIfMissing() async {
    final existing = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['admin'],
      limit: 1,
    );
    if (existing.isNotEmpty) return;

    final login = const String.fromEnvironment('ADMIN_LOGIN', defaultValue: 'admin');
    final password = const String.fromEnvironment(
      'ADMIN_PASSWORD',
      defaultValue: 'admin123',
    );
    await db.insert('users', {
      'full_name': 'Администратор',
      'login': login,
      'password': password,
      'role': 'admin',
    });
  }

  Future<AppUser?> login(String login, String password) async {
    final rows = await db.query(
      'users',
      where: 'login = ? AND password = ?',
      whereArgs: [login.trim(), password.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<List<AppUser>> getTeachers() async {
    final rows = await db.query('users', where: 'role = ?', whereArgs: ['teacher']);
    return rows.map(AppUser.fromMap).toList();
  }

  Future<void> addTeacher({
    required String fullName,
    required String login,
    required String password,
  }) async {
    await db.insert('users', {
      'full_name': fullName.trim(),
      'login': login.trim(),
      'password': password.trim(),
      'role': 'teacher',
    });
  }

  Future<void> updateTeacher(
    int id, {
    required String fullName,
    required String login,
    required String password,
  }) async {
    await db.update(
      'users',
      {
        'full_name': fullName.trim(),
        'login': login.trim(),
        'password': password.trim(),
      },
      where: 'id = ? AND role = ?',
      whereArgs: [id, 'teacher'],
    );
  }

  Future<void> deleteTeacher(int id) async {
    await db.delete('users', where: 'id = ? AND role = ?', whereArgs: [id, 'teacher']);
  }

  Future<void> updateOwnCredentials(
    int id, {
    required String login,
    required String password,
  }) async {
    await db.update(
      'users',
      {'login': login.trim(), 'password': password.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<AppUser> getUserById(int id) async {
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return AppUser.fromMap(rows.first);
  }

  Future<List<SchoolGroup>> getGroups() async {
    final rows = await db.query('school_groups', orderBy: 'name');
    return rows.map(SchoolGroup.fromMap).toList();
  }

  Future<int> addGroup(String name, String description) async {
    return db.insert('school_groups', {'name': name.trim(), 'description': description.trim()});
  }

  Future<void> updateGroup(int id, String name, String description) async {
    await db.update(
      'school_groups',
      {'name': name.trim(), 'description': description.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteGroup(int id) async {
    await db.delete('students', where: 'group_id = ?', whereArgs: [id]);
    await db.delete('school_groups', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Student>> getStudentsByGroup(int groupId) async {
    final rows = await db.query(
      'students',
      where: 'group_id = ?',
      whereArgs: [groupId],
      orderBy: 'full_name',
    );
    return rows.map(Student.fromMap).toList();
  }

  Future<void> addStudent({
    required int groupId,
    required String fullName,
    required String childContact,
    required String parentContact,
    required String birthDate,
  }) async {
    await db.insert('students', {
      'group_id': groupId,
      'full_name': fullName.trim(),
      'child_contact': childContact.trim(),
      'parent_contact': parentContact.trim(),
      'birth_date': birthDate.trim(),
    });
  }

  Future<void> updateStudent(
    int id, {
    required String fullName,
    required String childContact,
    required String parentContact,
    required String birthDate,
  }) async {
    await db.update(
      'students',
      {
        'full_name': fullName.trim(),
        'child_contact': childContact.trim(),
        'parent_contact': parentContact.trim(),
        'birth_date': birthDate.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteStudent(int id) async {
    await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> buildReportText() async {
    final groups = await getGroups();
    final buffer = StringBuffer();
    buffer.writeln('ОТЧЕТ ПО ГРУППАМ И УЧАЩИМСЯ');
    buffer.writeln('===========================');
    for (final group in groups) {
      buffer.writeln('\nГруппа: ${group.name}');
      if (group.description.isNotEmpty) {
        buffer.writeln('Описание: ${group.description}');
      }
      final students = await getStudentsByGroup(group.id);
      if (students.isEmpty) {
        buffer.writeln('  (нет учащихся)');
        continue;
      }
      for (var i = 0; i < students.length; i++) {
        final student = students[i];
        buffer.writeln(
          '  ${i + 1}. ${student.fullName}, ДР: ${student.birthDate}, '
          'Контакт ребенка: ${student.childContact}, Родители: ${student.parentContact}',
        );
      }
    }
    return buffer.toString();
  }
}
