import 'package:flutter/material.dart';

class ResponsiveHelper {
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 1024;
  static const double _desktopBreakpoint = 1200;

  /// Obtiene el tipo de dispositivo basado en el ancho de pantalla
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < _mobileBreakpoint) {
      return DeviceType.mobile;
    } else if (width < _tabletBreakpoint) {
      return DeviceType.tablet;
    } else if (width < _desktopBreakpoint) {
      return DeviceType.laptop;
    } else {
      return DeviceType.desktop;
    }
  }

  /// Obtiene información del tamaño de pantalla
  static ScreenInfo getScreenInfo(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final deviceType = getDeviceType(context);

    return ScreenInfo(
      width: size.width,
      height: size.height,
      deviceType: deviceType,
      isLandscape: size.width > size.height,
    );
  }

  /// Calcula padding responsivo
  static EdgeInsets getResponsivePadding(
    BuildContext context, {
    double mobile = 16.0,
    double tablet = 24.0,
    double laptop = 32.0,
    double desktop = 48.0,
  }) {
    final deviceType = getDeviceType(context);

    double padding;
    switch (deviceType) {
      case DeviceType.mobile:
        padding = mobile;
        break;
      case DeviceType.tablet:
        padding = tablet;
        break;
      case DeviceType.laptop:
        padding = laptop;
        break;
      case DeviceType.desktop:
        padding = desktop;
        break;
    }

    return EdgeInsets.all(padding);
  }

  /// Calcula padding horizontal responsivo
  static EdgeInsets getResponsiveHorizontalPadding(
    BuildContext context, {
    double mobile = 16.0,
    double tablet = 32.0,
    double laptop = 48.0,
    double desktop = 64.0,
  }) {
    final deviceType = getDeviceType(context);

    double padding;
    switch (deviceType) {
      case DeviceType.mobile:
        padding = mobile;
        break;
      case DeviceType.tablet:
        padding = tablet;
        break;
      case DeviceType.laptop:
        padding = laptop;
        break;
      case DeviceType.desktop:
        padding = desktop;
        break;
    }

    return EdgeInsets.symmetric(horizontal: padding);
  }

  /// Obtiene tamaño de fuente responsivo
  static double getResponsiveFontSize(
    BuildContext context, {
    double mobile = 14.0,
    double tablet = 16.0,
    double laptop = 18.0,
    double desktop = 20.0,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
    }
  }

  /// Obtiene altura de botón responsiva
  static double getResponsiveButtonHeight(
    BuildContext context, {
    double mobile = 48.0,
    double tablet = 56.0,
    double laptop = 64.0,
    double desktop = 72.0,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
    }
  }

  /// Calcula un valor basado en el ancho de pantalla (escala fluida)
  static double getScaledValue(
    BuildContext context,
    double baseValue, {
    double minScale = 0.7,
    double maxScale = 1.3,
  }) {
    final width = MediaQuery.of(context).size.width;

    // Normalizar el ancho entre 0 y 1
    final normalizedWidth = (width - 320) / (1920 - 320);
    final clampedWidth = normalizedWidth.clamp(0.0, 1.0);

    // Interpolar entre minScale y maxScale
    final scale = minScale + (maxScale - minScale) * clampedWidth;

    return baseValue * scale;
  }

  /// Widget responsivo que cambia según el tipo de dispositivo
  static Widget responsive(
    BuildContext context, {
    Widget? mobile,
    Widget? tablet,
    Widget? laptop,
    Widget? desktop,
    required Widget defaultWidget,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile ?? defaultWidget;
      case DeviceType.tablet:
        return tablet ?? mobile ?? defaultWidget;
      case DeviceType.laptop:
        return laptop ?? tablet ?? mobile ?? defaultWidget;
      case DeviceType.desktop:
        return desktop ?? laptop ?? tablet ?? mobile ?? defaultWidget;
    }
  }

  /// Obtiene el número de columnas para un layout en grid
  static int getGridColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int laptop = 3,
    int desktop = 4,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
    }
  }

  /// Obtiene el flex apropiado para layouts responsivos
  static int getResponsiveFlex(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int laptop = 3,
    int desktop = 4,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.laptop:
        return laptop;
      case DeviceType.desktop:
        return desktop;
    }
  }

  /// Calcula el ancho máximo del contenido
  static double getMaxContentWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width > 1200) {
      return 1200; // Máximo para desktop
    } else if (width > 1024) {
      return width * 0.9; // 90% para laptop
    } else {
      return width; // Ancho completo para tablet y mobile
    }
  }
}

enum DeviceType {
  mobile,
  tablet,
  laptop,
  desktop,
}

class ScreenInfo {
  final double width;
  final double height;
  final DeviceType deviceType;
  final bool isLandscape;

  ScreenInfo({
    required this.width,
    required this.height,
    required this.deviceType,
    required this.isLandscape,
  });
}

/// Widget que proporciona información de pantalla a sus hijos
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenInfo screenInfo) builder;

  const ResponsiveBuilder({
    Key? key,
    required this.builder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenInfo = ResponsiveHelper.getScreenInfo(context);
    return builder(context, screenInfo);
  }
}
