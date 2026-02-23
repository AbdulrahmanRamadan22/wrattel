import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/helpers/app_validators.dart';

class PasswordField extends StatelessWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.isPasswordVisible,
    required this.onTogglePassword,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool isPasswordVisible;
  final VoidCallback onTogglePassword;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      controller: controller,
      hintText: 'أدخل كلمة المرور',
      labelText: 'كلمة المرور',
      isObscureText: !isPasswordVisible,
      textDirection: TextDirection.ltr,
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        icon: Icon(
          isPasswordVisible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
        onPressed: onTogglePassword,
      ),
      onChanged: onChanged,
      validator: AppValidators.password,
    );
  }
}