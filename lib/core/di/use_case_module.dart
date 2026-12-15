import 'package:injectable/injectable.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/request_code.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/verify_code.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/load_tasks.dart';
import '../../features/tasks/domain/usecases/save_tasks.dart';

@module
abstract class UseCaseModule {
  RequestCode requestCode(AuthRepository repository) => RequestCode(repository);
  VerifyCode verifyCode(AuthRepository repository) => VerifyCode(repository);
  RestoreSession restoreSession(AuthRepository repository) =>
      RestoreSession(repository);
  SignOut signOut(AuthRepository repository) => SignOut(repository);
  LoadTasks loadTasks(TaskRepository repository) => LoadTasks(repository);
  SaveTasks saveTasks(TaskRepository repository) => SaveTasks(repository);
}
