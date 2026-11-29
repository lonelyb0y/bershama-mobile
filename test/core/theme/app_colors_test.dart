import 'package:bershama_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the exact Bershama brand palette from Figma', () {
    expect(AppColors.navy, const Color(0xFF071329));
    expect(AppColors.darkBlue, const Color(0xFF102B55));
    expect(AppColors.primaryBlue, const Color(0xFF2457A7));
    expect(AppColors.brightBlue, const Color(0xFF2878D0));
    expect(AppColors.cyan, const Color(0xFF36A9E1));
    expect(AppColors.white, const Color(0xFFFFFFFF));
    expect(AppColors.lightBackground, const Color(0xFFF4F7FB));
  });
}
