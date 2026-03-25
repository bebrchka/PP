class SchoolGroup {
  final int id;
  final String name;
  final String description;

  const SchoolGroup({
    required this.id,
    required this.name,
    required this.description,
  });

  factory SchoolGroup.fromMap(Map<String, Object?> map) => SchoolGroup(
    id: map['id'] as int,
    name: map['name'] as String,
    description: map['description'] as String? ?? '',
  );
}
