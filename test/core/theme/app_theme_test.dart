import 'package:bershama_mobile/core/theme/app_colors.dart';
import 'package:bershama_mobile/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light theme uses Inter + Bershama ColorScheme', () {
    final t = AppTheme.light();
    expect(t.colorScheme.primary, AppColors.primaryBlue);
    expect(t.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(t.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(t.textTheme.bodyMedium?.fontSize, 14);
    expect(t.textTheme.titleLarge?.fontSize, 22);
    expect(t.brightness, Brightness.light);
  });

  test('dark theme is provided and bright', () {
    final t = AppTheme.dark();
    expect(t.brightness, Brightness.dark);
    expect(t.textTheme.bodyMedium?.fontFamily, 'Inter');
  });
}
