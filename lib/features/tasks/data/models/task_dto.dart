import '../../domain/entities/task.dart';

class TaskDto {
  const TaskDto(this.id, this.title, this.done);
  factory TaskDto.fromJson(Map<String, Object?> json) => TaskDto(
    json['id'] as String,
    json['title'] as String,
    json['done'] as bool,
  );
  factory TaskDto.fromEntity(Task task) =>
      TaskDto(task.id, task.title, task.done);

  final String id;
  final String title;
  final bool done;

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'done': done};
  Task toEntity() => Task(id: id, title: title, done: done);
}
