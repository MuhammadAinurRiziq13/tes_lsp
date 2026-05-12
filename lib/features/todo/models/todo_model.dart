import 'package:equatable/equatable.dart';

class TodoModel extends Equatable {
  final int? id;
  final String title;
  final String description;
  final String dueDate;
  final String category;
  final bool isDone;
  final String createdAt;

  const TodoModel({
    this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    required this.category,
    this.isDone = false,
    required this.createdAt,
  });

  TodoModel copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    String? category,
    bool? isDone,
    String? createdAt,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'category': category,
      'is_done': isDone ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory TodoModel.fromMap(Map<String, dynamic> map) {
    return TodoModel(
      id: map['id']?.toInt(),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dueDate: map['due_date'] ?? '',
      category: map['category'] ?? '',
      isDone: (map['is_done'] as int) == 1,
      createdAt: map['created_at'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dueDate,
        category,
        isDone,
        createdAt,
      ];
}
