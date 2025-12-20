import 'package:flutter/material.dart';

// Enum para identificar el tipo de pantalla
enum DeviceType { mobile, tablet, laptop, desktop }

class ScreenInfo {
  final double width;
  final double height;
  final DeviceType deviceType;
  ScreenInfo(this.width, this.height, this.deviceType);
}

class ResponsiveHelper {
  static ScreenInfo getScreenInfo(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (size.width < 600) {
      return ScreenInfo(size.width, size.height, DeviceType.mobile);
    }
    if (size.width < 1024) {
      return ScreenInfo(size.width, size.height, DeviceType.tablet);
    }
    if (size.width < 1400) {
      return ScreenInfo(size.width, size.height, DeviceType.laptop);
    }
    return ScreenInfo(size.width, size.height, DeviceType.desktop);
  }

  static double getResponsiveFontSize(
    BuildContext context, {
    double mobile = 14,
    double tablet = 16,
    double laptop = 18,
    double desktop = 20,
  }) {
    final info = getScreenInfo(context);
    switch (info.deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
      default:
        return mobile;
    }
  }

  static double getScaledValue(
    BuildContext context,
    double value, {
    double minScale = 0.7,
    double maxScale = 1.4,
  }) {
    final info = getScreenInfo(context);
    double scale;
    switch (info.deviceType) {
      case DeviceType.mobile:
        scale = minScale;
        break;
      case DeviceType.tablet:
        scale = 1.0;
        break;
      case DeviceType.laptop:
        scale = 1.1;
        break;
      case DeviceType.desktop:
        scale = maxScale;
        break;
      default:
        scale = 1.0;
        break;
    }
    return value * scale;
  }

  static EdgeInsets getResponsivePadding(BuildContext context) {
    final info = getScreenInfo(context);
    switch (info.deviceType) {
      case DeviceType.mobile:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      case DeviceType.tablet:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 18);
      case DeviceType.laptop:
        return const EdgeInsets.symmetric(horizontal: 54, vertical: 16);
      case DeviceType.desktop:
        return const EdgeInsets.symmetric(horizontal: 90, vertical: 20);
      default:
        return const EdgeInsets.all(16);
    }
  }

  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    final info = getScreenInfo(context);
    switch (info.deviceType) {
      case DeviceType.mobile:
        return const EdgeInsets.symmetric(horizontal: 12);
      case DeviceType.tablet:
        return const EdgeInsets.symmetric(horizontal: 50);
      case DeviceType.laptop:
        return const EdgeInsets.symmetric(horizontal: 100);
      case DeviceType.desktop:
        return const EdgeInsets.symmetric(horizontal: 180);
      default:
        return const EdgeInsets.symmetric(horizontal: 12);
    }
  }

  static double getResponsiveButtonHeight(
    BuildContext context, {
    double mobile = 55,
    double tablet = 65,
    double laptop = 75,
    double desktop = 82,
  }) {
    final info = getScreenInfo(context);
    switch (info.deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
      default:
        return mobile;
    }
  }

  static Widget responsive(
    BuildContext context, {
    required Widget mobile,
    Widget? tablet,
    Widget? defaultWidget,
  }) {
    final info = getScreenInfo(context);
    if (info.deviceType == DeviceType.mobile) return mobile;
    if (info.deviceType == DeviceType.tablet) return tablet ?? mobile;
    return defaultWidget ?? tablet ?? mobile;
  }

  static double getMaxContentWidth(BuildContext context) {
    final info = getScreenInfo(context);
    switch (info.deviceType) {
      case DeviceType.desktop:
        return 1000;
      case DeviceType.laptop:
        return 800;
      default:
        return double.infinity;
    }
  }
}
