import 'package:flutter/material.dart';
import 'package:team_workspace/core/widgets/app_text_field.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.labelText,
    required this.validator,
    super.key,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?) validator;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    labelText: labelText,
    validator: validator,
    obscureText: obscureText,
    keyboardType: keyboardType,
  );
}
