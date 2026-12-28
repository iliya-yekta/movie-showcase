import 'package:flutter/material.dart';

/// Layer: Core (Brand palette)
/// Purpose: The ONLY color constants allowed in the app.
///
/// Brand rules:
/// - Use these four brand colors (`teal`, `deepTeal`, `navy`, `orange`) plus
///   `nearWhite`/`white` and `withValues(alpha: ...)` variants of them.
/// - Never introduce arbitrary seed colors or hex literals in page files.
abstract final class AppColors {
  static const teal = Color(0xFF157A7A);
  static const deepTeal = Color(0xFF0B4352);
  static const navy = Color(0xFF0F1C38);
  static const orange = Color(0xFFFA932C);

  static const nearWhite = Color(0xFFF5F8F9);
  static const white = Color(0xFFFFFFFF);
  static const mutedLight = Color(0xFFB9C7C9);
  static const mutedDark = Color(0xFF6D7F83);
}
