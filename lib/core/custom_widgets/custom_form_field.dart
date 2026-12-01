import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CustomFormField extends StatelessWidget {
  const CustomFormField({
    super.key,
    required this.label,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
    this.onChanged,
    this.inputFormatters,
    this.maxLength,
    this.autofillHints,
  });
  final String label;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext c) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    obscureText: obscureText,
    autocorrect: !obscureText,
    validator: validator,
    onChanged: onChanged,
    inputFormatters: inputFormatters,
    maxLength: maxLength,
    autofillHints: autofillHints,
    decoration: InputDecoration(labelText: label),
  );
}
