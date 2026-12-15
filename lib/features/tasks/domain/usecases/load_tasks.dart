import 'package:fpdart/fpdart.dart' hide Task;

import '../../../../core/error/failures.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class LoadTasks {
  const LoadTasks(this._repository);
  final TaskRepository _repository;

  Future<Either<Failure, List<Task>>> call() => _repository.load();
}
