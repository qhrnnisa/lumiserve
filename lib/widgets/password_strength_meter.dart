import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Live password strength bar shown on the New Account page.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  /// 0 (very weak) … 4 (strong)
  static int score(String p) {
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    return s;
  }

  static const List<String> _labels = [
    'Very weak',
    'Weak',
    'Fair',
    'Good',
    'Strong',
  ];

  static const List<Color> _colors = [
    AppColors.error,
    Color(0xFFF07A3C),
    Color(0xFFF2A93B),
    Color(0xFF2F80ED),
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final s = score(password);
    final color = _colors[s];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: s == 0 ? 0.08 : s / 4,
                minHeight: 6,
                color: color,
                backgroundColor: AppColors.inputBorder,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _labels[s],
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
