class Habit {
  final String id;
  final String title;
  final String description;
  final String category;
  final int iconIndex;
  final bool isDone;
  final String createdAt;

  const Habit({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.iconIndex = 0,
    this.isDone = false,
    required this.createdAt,
  });

  static int _counter = 0;
  static String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}${_counter++}';

  Habit copyWith({
    String? title,
    String? description,
    String? category,
    int? iconIndex,
    bool? isDone,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      iconIndex: iconIndex ?? this.iconIndex,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }

  // ---- SQLite ----
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'icon_index': iconIndex,
        'is_done': isDone ? 1 : 0,
        'created_at': createdAt,
      };

  factory Habit.fromMap(Map<String, Object?> map) {
    return Habit(
      id: map['id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      iconIndex: (map['icon_index'] as int?) ?? 0,
      isDone: (map['is_done'] as int?) == 1,
      createdAt: (map['created_at'] as String?) ?? '',
    );
  }

  // ---- Firestore ----
  Map<String, dynamic> toCloud() => {
        'title': title,
        'description': description,
        'category': category,
        'iconIndex': iconIndex,
        'isDone': isDone,
        'createdAt': createdAt,
      };

  factory Habit.fromCloud(String id, Map<String, dynamic> map) {
    return Habit(
      id: id,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      iconIndex: (map['iconIndex'] as num?)?.toInt() ?? 0,
      isDone: (map['isDone'] as bool?) ?? false,
      createdAt: (map['createdAt'] as String?) ?? '',
    );
  }
}
