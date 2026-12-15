import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/task.dart';
import '../cubit/tasks_cubit.dart';
import '../widgets/task_row.dart';
import '../../../../core/app_strings.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({this.showInspector, super.key});
  final VoidCallback? showInspector;

  Future<void> _edit(BuildContext context, [Task? task]) async {
    final title = await context.pushNamed<String>(
      Routes.editTaskName,
      extra: task == null ? null : TaskEditorArgs(task.title),
    );
    if (!context.mounted || title == null) return;
    final cubit = context.read<TasksCubit>();
    if (task == null) {
      await cubit.add(title);
    } else {
      await cubit.rename(task.id, title);
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthCubit, AuthState>(
    listener: (context, state) {
      switch (state) {
        case AuthSignedIn(failure: final failure?):
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
        case AuthRestoring() ||
            AuthSignedOut() ||
            AuthRequesting() ||
            AuthCodeSent() ||
            AuthVerifying() ||
            AuthSignedIn() ||
            AuthSigningOut():
          break;
      }
    },
    child: AppScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: BrandMark()),
              if (showInspector case final show?)
                IconButton(
                  tooltip: AppStrings.inspector,
                  icon: const Icon(Icons.monitor_heart_outlined),
                  onPressed: show,
                ),
              IconButton(
                tooltip: AppStrings.signOut,
                icon: const Icon(Icons.logout_rounded),
                onPressed: context.read<AuthCubit>().signOut,
              ),
            ],
          ),
          SizedBox(height: 32.h.clamp(24.0, 44.0)),
          BlocBuilder<TasksCubit, TasksState>(
            builder: (context, state) => switch (state) {
              TasksLoading() => const AppLoader(),
              TasksLoadFailed(:final failure) => AppErrorView(
                failure.message,
                onRetry: context.read<TasksCubit>().load,
              ),
              TasksReady(:final tasks, :final saving, :final failure) =>
                _TasksContent(
                  tasks: tasks,
                  saving: saving,
                  error: failure?.message,
                  onEdit: (task) => _edit(context, task),
                ),
            },
          ),
        ],
      ),
    ),
  );
}

class _TasksContent extends StatelessWidget {
  const _TasksContent({
    required this.tasks,
    required this.saving,
    required this.error,
    required this.onEdit,
  });
  final List<Task> tasks;
  final bool saving;
  final String? error;
  final ValueChanged<Task?> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<TasksCubit>();
    final completed = tasks.where((task) => task.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.myTasks,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: 40.sp.clamp(32.0, 48.0),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.taskProgress(completed, tasks.length),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: tasks.isEmpty ? 0 : completed / tasks.length,
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: AppStrings.newTask,
            icon: Icons.add_rounded,
            onPressed: saving ? null : () => onEdit(null),
          ),
        ),
        if (error case final message?) ...[
          const SizedBox(height: 12),
          AppErrorView(message),
        ],
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: tasks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.playlist_add_check_rounded,
                        color: theme.colorScheme.primary,
                        size: 34,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.noTasks,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (final (index, task) in tasks.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      TaskRow(
                        key: ValueKey(task.id),
                        task: task,
                        enabled: !saving,
                        onToggle: (_) => cubit.toggle(task.id),
                        onAction: (action) => switch (action) {
                          TaskAction.edit => onEdit(task),
                          TaskAction.delete => cubit.remove(task.id),
                        },
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
