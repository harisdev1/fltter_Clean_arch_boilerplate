import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';
import '../../../../core/app_strings.dart';

enum TaskAction { edit, delete }

class TaskRow extends StatelessWidget {
  const TaskRow({
    required this.task,
    required this.enabled,
    required this.onToggle,
    required this.onAction,
    super.key,
  });

  final Task task;
  final bool enabled;
  final ValueChanged<bool?> onToggle;
  final ValueChanged<TaskAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Checkbox(
        value: task.done,
        onChanged: enabled ? onToggle : null,
        semanticLabel: task.done
            ? AppStrings.reopenTask
            : AppStrings.completeTask,
      ),
      title: Text(
        task.title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: task.done
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onSurface,
          decoration: task.done ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: PopupMenuButton<TaskAction>(
        tooltip: AppStrings.taskOptions,
        enabled: enabled,
        onSelected: onAction,
        itemBuilder: (_) => const [
          PopupMenuItem(value: TaskAction.edit, child: Text(AppStrings.edit)),
          PopupMenuItem(
            value: TaskAction.delete,
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}
