class CourseModel {
  final String id;
  final String title;
  final String description;
  final String level;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
  });

  factory CourseModel.fromMap(String id, Map<String, dynamic> data) {
    return CourseModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      level: data['level'] ?? 'Débutant',
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'level': level,
      };
}
