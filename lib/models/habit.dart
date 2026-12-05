class Habit {
  final int? id;
  final String title;
  final String description;
  final String category;
  final bool isDone;
  final String createdAt;

  const Habit({
    this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.isDone = false,
    required this.createdAt,
  });

  Habit copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    bool? isDone,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'is_done': isDone ? 1 : 0,
        'created_at': createdAt,
      };

  factory Habit.fromMap(Map<String, Object?> map) {
    return Habit(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      isDone: (map['is_done'] as int) == 1,
      createdAt: (map['created_at'] as String?) ?? '',
    );
  }
}
