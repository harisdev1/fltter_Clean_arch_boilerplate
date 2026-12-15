import 'package:fpdart/fpdart.dart' hide Task;

import '../../../../core/error/failures.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';
import '../../../../core/app_strings.dart';

class SaveTasks {
  const SaveTasks(this._repository);
  final TaskRepository _repository;

  Future<Either<Failure, Unit>> call(List<Task> tasks) {
    if (tasks.any(
      (task) => task.title.trim().isEmpty || task.title.length > 120,
    )) {
      return Future.value(
        const Left(InvalidInputFailure(AppStrings.invalidTask)),
      );
    }
    return _repository.save(tasks);
  }
}
