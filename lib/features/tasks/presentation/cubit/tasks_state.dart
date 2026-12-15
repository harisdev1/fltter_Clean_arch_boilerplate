part of 'tasks_cubit.dart';

sealed class TasksState extends Equatable {
  const TasksState();
  @override
  List<Object?> get props => [];
}

final class TasksLoading extends TasksState {
  const TasksLoading();
}

final class TasksLoadFailed extends TasksState {
  const TasksLoadFailed(this.failure);
  final Failure failure;
  @override
  List<Object> get props => [failure];
}

final class TasksReady extends TasksState {
  const TasksReady(this.tasks, {this.saving = false, this.failure});
  final List<Task> tasks;
  final bool saving;
  final Failure? failure;
  @override
  List<Object?> get props => [tasks, saving, failure];
}
