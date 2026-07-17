import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppUtils {
  AppUtils._();

  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final color = isError
        ? AppColors.error
        : isSuccess
            ? AppColors.success
            : AppColors.primary;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static String formatCurrency(double amount) => '₱${amount.toStringAsFixed(2)}';

  static String formatCurrencyCompact(double amount) =>
      amount >= 1000 ? '₱${(amount / 1000).toStringAsFixed(1)}k' : '₱${amount.toStringAsFixed(0)}';
}
