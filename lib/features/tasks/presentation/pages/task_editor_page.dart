import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/app_strings.dart';

class TaskEditorPage extends StatefulWidget {
  const TaskEditorPage({this.initialTitle, super.key});
  final String? initialTitle;

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  late final _title = TextEditingController(text: widget.initialTitle);

  void _submit() {
    final title = _title.text.trim();
    if (title.isNotEmpty) context.pop(title);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    maxWidth: 485,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: BackButton(onPressed: () => context.pop()),
        ),
        Text(
          widget.initialTitle == null
              ? AppStrings.newTask
              : AppStrings.editTask,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 24),
        AppTextField(
          label: AppStrings.taskTitle,
          controller: _title,
          maxLength: 120,
          autofocus: true,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _title,
          builder: (context, value, _) => AppButton(
            label: AppStrings.saveTask,
            onPressed: value.text.trim().isEmpty ? null : _submit,
          ),
        ),
      ],
    ),
  );
}
