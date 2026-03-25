class Student {
  final int id;
  final int groupId;
  final String fullName;
  final String childContact;
  final String parentContact;
  final String birthDate;

  const Student({
    required this.id,
    required this.groupId,
    required this.fullName,
    required this.childContact,
    required this.parentContact,
    required this.birthDate,
  });

  factory Student.fromMap(Map<String, Object?> map) => Student(
    id: map['id'] as int,
    groupId: map['group_id'] as int,
    fullName: map['full_name'] as String,
    childContact: map['child_contact'] as String? ?? '',
    parentContact: map['parent_contact'] as String? ?? '',
    birthDate: map['birth_date'] as String? ?? '',
  );
}
