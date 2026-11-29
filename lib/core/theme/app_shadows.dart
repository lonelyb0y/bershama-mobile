import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Elevation. Level 0 workspace/no shadow; Level 1 `0,3 / 12`, 4% navy.
abstract final class AppShadows {
  static const List<BoxShadow> none = <BoxShadow>[];

  static const List<BoxShadow> level1 = <BoxShadow>[
    BoxShadow(
      color: Color(0x0A071329), // 4% navy
      blurRadius: 12,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> navySoft = <BoxShadow>[
    BoxShadow(color: AppColors.navy, blurRadius: 0, offset: Offset.zero),
  ];
}
