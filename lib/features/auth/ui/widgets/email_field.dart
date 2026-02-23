import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/helpers/app_validators.dart';

class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      controller: controller,
      hintText: 'أدخل بريدك الإلكتروني',
      labelText: 'البريد الإلكتروني',
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      prefixIcon: const Icon(Icons.email_outlined),
      validator: AppValidators.email,
    );
  }
}