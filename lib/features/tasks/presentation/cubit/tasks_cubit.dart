import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/load_tasks.dart';
import '../../domain/usecases/save_tasks.dart';

part 'tasks_state.dart';

@injectable
class TasksCubit extends Cubit<TasksState> {
  TasksCubit(this._load, this._save) : super(const TasksLoading());
  final LoadTasks _load;
  final SaveTasks _save;

  Future<void> load() async {
    emit(const TasksLoading());
    final result = await _load();
    if (isClosed) return;
    emit(result.match(TasksLoadFailed.new, TasksReady.new));
  }

  Future<void> add(String title) => _update((tasks) {
    final time = DateTime.now().microsecondsSinceEpoch;
    var id = time;
    while (tasks.any((task) => task.id == id.toString())) {
      id++;
    }
    return [Task(id: id.toString(), title: title.trim()), ...tasks];
  });
  Future<void> rename(String id, String title) => _update(
    (tasks) => [
      for (final task in tasks)
        task.id == id ? task.copyWith(title: title.trim()) : task,
    ],
  );
  Future<void> toggle(String id) => _update(
    (tasks) => [
      for (final task in tasks)
        task.id == id ? task.copyWith(done: !task.done) : task,
    ],
  );
  Future<void> remove(String id) => _update(
    (tasks) => [
      for (final task in tasks)
        if (task.id != id) task,
    ],
  );

  Future<void> _update(List<Task> Function(List<Task>) edit) async {
    if (state case TasksReady(:final tasks, :final saving) when !saving) {
      emit(TasksReady(tasks, saving: true));
      final updated = List<Task>.unmodifiable(edit(tasks));
      final result = await _save(updated);
      if (isClosed) return;
      emit(
        result.match(
          (failure) => TasksReady(tasks, failure: failure),
          (_) => TasksReady(updated),
        ),
      );
    }
  }
}
