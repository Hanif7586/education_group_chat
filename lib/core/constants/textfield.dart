import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextFields {
  static InputDecoration get defaultInputDecoration => const InputDecoration(
        border: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryColor,
            width: 2,
          ),
        ),
      );
}
