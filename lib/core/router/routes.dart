abstract final class Routes {
  static const loading = '/';
  static const login = '/login';
  static const otp = '/verify';
  static const tasks = '/tasks';
  static const editTask = 'edit';
  static const editTaskName = 'edit-task';
}

class TaskEditorArgs {
  const TaskEditorArgs(this.title);
  final String title;
}
