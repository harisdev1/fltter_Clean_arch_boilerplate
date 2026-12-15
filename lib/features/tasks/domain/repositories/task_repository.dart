import 'package:fpdart/fpdart.dart' hide Task;

import '../../../../core/error/failures.dart';
import '../entities/task.dart';

abstract interface class TaskRepository {
  Future<Either<Failure, List<Task>>> load();
  Future<Either<Failure, Unit>> save(List<Task> tasks);
}
