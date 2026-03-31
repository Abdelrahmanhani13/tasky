import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.validator,
    required this.textTitle,
    this.maxLines,
  });

  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  final String textTitle;
  final int? maxLines;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(textTitle, style: Theme.of(context).textTheme.labelSmall),
        SizedBox(height: AppSizes.h8),
        TextFormField(
          validator: validator,
          controller: controller,
          cursorColor: Colors.white,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hintText),
        ),
      ],
    );
  }
}
