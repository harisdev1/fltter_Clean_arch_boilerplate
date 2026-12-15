import 'package:fpdart/fpdart.dart' hide Task;
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../models/task_dto.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._local);
  final TaskLocalDataSource _local;

  @override
  Future<Either<Failure, List<Task>>> load() => _attempt(
    () async =>
        List.unmodifiable((await _local.load()).map((task) => task.toEntity())),
  );

  @override
  Future<Either<Failure, Unit>> save(List<Task> tasks) => _attempt(() async {
    await _local.save(tasks.map(TaskDto.fromEntity).toList());
    return unit;
  });

  Future<Either<Failure, T>> _attempt<T>(Future<T> Function() call) =>
      TaskEither<Failure, T>.tryCatch(
        call,
        (error, _) => error is CacheException
            ? const CacheFailure()
            : const UnexpectedFailure(),
      ).run();
}
