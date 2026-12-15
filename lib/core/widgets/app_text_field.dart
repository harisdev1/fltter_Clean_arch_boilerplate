import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.initialValue = '',
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.keyboardType,
    this.validator,
    this.inputFormatters,
    this.autofillHints,
    this.enabled = true,
    this.maxLength,
    this.autofocus = false,
    super.key,
  });
  final String label;
  final String initialValue;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final int? maxLength;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: controller == null ? initialValue : null,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    keyboardType: keyboardType,
    validator: validator,
    inputFormatters: inputFormatters,
    autofillHints: autofillHints,
    enabled: enabled,
    maxLength: maxLength,
    autofocus: autofocus,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(labelText: label),
  );
}
