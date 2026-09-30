import 'package:flutter/material.dart';

import '../constant/app_constants.dart';

enum DeviceType { mobile, tablet, desktop }

class ResponsiveUtils {
  static DeviceType getDeviceType(double width) {
    if (width < AppConstants.mobileBreakpoint) {
      return DeviceType.mobile;
    }
    if (width < AppConstants.tabletBreakpoint) {
      return DeviceType.tablet;
    }
    return DeviceType.desktop;
  }

  static DeviceType getDeviceTypeFromContext(BuildContext context) {
    return getDeviceType(MediaQuery.sizeOf(context).width);
  }

  static bool isMobile(BuildContext context) =>
      getDeviceTypeFromContext(context) == DeviceType.mobile;

  static bool isTablet(BuildContext context) =>
      getDeviceTypeFromContext(context) == DeviceType.tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;

  static double contentPadding(BuildContext context) {
    if (isMobile(context)) return AppConstants.contentPaddingMobile;
    if (isTablet(context)) return AppConstants.contentPaddingTablet;
    return AppConstants.contentPaddingDesktop;
  }

  static int gridColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 4;
  }
}
