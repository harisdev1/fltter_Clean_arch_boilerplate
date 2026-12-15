import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/tasks/presentation/cubit/tasks_cubit.dart';
import '../../features/tasks/presentation/pages/task_editor_page.dart';
import '../../features/tasks/presentation/pages/tasks_page.dart';
import '../di/injection.dart';
import '../widgets/app_error_view.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_scaffold.dart';
import 'navigation_key.dart';
import 'routes.dart';
import '../app_strings.dart';

GoRouter createRouter(
  AuthCubit auth,
  Listenable refresh,
  VoidCallback? showInspector,
) => GoRouter(
  navigatorKey: rootNavigatorKey,
  refreshListenable: refresh,
  redirect: (context, state) {
    final path = state.uri.path;
    final destination = switch (auth.state) {
      AuthRestoring() => Routes.loading,
      AuthSignedOut() || AuthRequesting(challenge: null) => Routes.login,
      AuthCodeSent() || AuthVerifying() || AuthRequesting() => Routes.otp,
      AuthSignedIn() || AuthSigningOut() => switch (path) {
        Routes.loading || Routes.login || Routes.otp => Routes.tasks,
        _ => path,
      },
    };
    return destination == path ? null : destination;
  },
  routes: [
    GoRoute(
      path: Routes.loading,
      builder: (_, _) => const Scaffold(body: AppLoader()),
    ),
    GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
    GoRoute(path: Routes.otp, builder: (_, _) => const OtpPage()),
    GoRoute(
      path: Routes.tasks,
      builder: (_, _) => BlocProvider(
        create: (_) => getIt<TasksCubit>()..load(),
        child: TasksPage(showInspector: showInspector),
      ),
      routes: [
        GoRoute(
          name: Routes.editTaskName,
          path: Routes.editTask,
          builder: (context, state) => switch (state.extra) {
            null => const TaskEditorPage(),
            TaskEditorArgs(:final title) => TaskEditorPage(initialTitle: title),
            _ => const _RouteError(),
          },
        ),
      ],
    ),
  ],
  errorBuilder: (_, _) => const _RouteError(),
);

class AuthRefresh extends ChangeNotifier {
  AuthRefresh(AuthCubit cubit) {
    _subscription = cubit.stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class _RouteError extends StatelessWidget {
  const _RouteError();
  @override
  Widget build(BuildContext context) => AppScaffold(
    child: AppErrorView(
      AppStrings.pageMissing,
      onRetry: () => context.go(Routes.loading),
    ),
  );
}
