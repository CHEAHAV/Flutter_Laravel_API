class Todo {
  final int id;
  final String title;
  final String createdBy;
  final String? description;
  final String? pathName;
  final DateTime createdAt;

  Todo({
    required this.id,
    required this.title,
    required this.createdBy,
    required this.description,
    required this.pathName,
    required this.createdAt,
  });

  factory Todo.fromjson(Map<String, dynamic> json) {
    return Todo(
      id: json["id"],
      title: json["title"],
      createdBy: json["created_by"],
      description: json["description"],
      pathName: json["path_name"],
      createdAt: DateTime.parse(json["created_at"]),
    );
  }
}
