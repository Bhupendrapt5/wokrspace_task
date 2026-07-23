import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class AppSizes {
  AppSizes._();

  // Spacing — used in SizedBox height/width and padding values
  static double get xs => 4.r;
  static double get sm => 8.r;
  static double get md => 12.r;
  static double get lg => 16.r;
  static double get xl => 24.r;
  static double get xxl => 32.r;

  // One-off layout values
  static double get chipSpacing => 6.r;
  static double get emptyListTop => 120.h;
  static double get detailLabelWidth => 96.w;

  // Loading indicator sizes
  static double get indicatorSm => 16.r;
  static double get indicatorMd => 20.r;

  // Border radius
  static double get radiusMd => 12.r;

  // Font sizes (only for explicit TextStyle overrides)
  static double get fontSm => 12.sp;
  static double get fontMd => 16.sp;
}
