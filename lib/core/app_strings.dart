abstract final class AppStrings {
  static const appTitle = 'Taskline';
  static const signIn = 'Sign in';
  static const loginDescription =
      'Enter your email to get a six-digit sign-in code.';
  static const emailAddress = 'Email address';
  static const sendingCode = 'Sending code…';
  static const continueWithEmail = 'Continue with email';
  static const verifyEmail = 'Verify your email';
  static const changeEmail = 'Change email';
  static const resendCode = 'Resend code';
  static const otpSemantics = 'Six-digit verification code';
  static const completeTask = 'Complete task';
  static const reopenTask = 'Reopen task';
  static const taskOptions = 'Task options';
  static const edit = 'Edit';
  static const delete = 'Delete';
  static const newTask = 'New task';
  static const editTask = 'Edit task';
  static const taskTitle = 'Task title';
  static const saveTask = 'Save task';
  static const signOut = 'Sign out';
  static const inspector = 'HTTP inspector';
  static const myTasks = 'My tasks';
  static const noTasks = 'No tasks yet';
  static const retry = 'Try again';
  static const pageMissing = 'This page could not be found.';
  static const serverError = 'The service is unavailable. Try again shortly.';
  static const networkError = 'Check your connection and try again.';
  static const cacheError = 'Could not access saved data. Try again.';
  static const expiredSession = 'Your session has expired. Sign in again.';
  static const invalidCode = 'That code is incorrect or expired.';
  static const unexpectedError = 'Something went wrong. Try again.';
  static const invalidEmail = 'Enter a valid email address.';
  static const shortCode = 'Enter the six-digit code.';
  static const invalidTask = 'Use between 1 and 120 characters for a task.';

  static String otpDescription(String email) =>
      'Enter the six-digit code for $email.';
  static String demoCode(String code) => 'Demo code: $code';
  static String taskProgress(int completed, int total) =>
      '$completed of $total complete';
}
