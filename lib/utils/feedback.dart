import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shows a green (success) or red (error) floating snack bar.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  showAppSnackBarOn(ScaffoldMessenger.of(context), message, isError: isError);
}

/// Same as [showAppSnackBar] but with a messenger captured before an `await`.
void showAppSnackBarOn(
  ScaffoldMessengerState messenger,
  String message, {
  bool isError = false,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
}
