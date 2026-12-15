import 'package:fpdart/fpdart.dart' hide Task;
import 'package:injectable/injectable.dart';

import '../../../../core/error/exception_to_failure_mapper.dart';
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
  Future<Either<Failure, List<Task>>> load() async {
    try {
      final models = await _local.load();
      final tasks = models.map((model) => model.toEntity());
      return Right(List.unmodifiable(tasks));
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> save(List<Task> tasks) async {
    try {
      final models = tasks.map(TaskDto.fromEntity).toList();
      await _local.save(models);
      return const Right(unit);
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }
}
