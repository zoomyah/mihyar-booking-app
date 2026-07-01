import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihyar/core/theme/app_theme.dart';

void main() {
  testWidgets('appTheme builds for both brightness modes without error',
      (tester) async {
    expect(() => appTheme(Brightness.light), returnsNormally);
    expect(() => appTheme(Brightness.dark, isRtl: true), returnsNormally);
  });

  testWidgets('appTheme exposes emerald primary color in light mode',
      (tester) async {
    final theme = appTheme(Brightness.light);
    expect(theme.colorScheme.primary, const Color(0xFF0F7B5A));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFFAF9F6));
  });
}
