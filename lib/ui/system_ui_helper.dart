import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SystemUIHelper {
  /// Widget que se actualiza automáticamente al montar/desmontar la pantalla
  static Widget withAutoStatusBar({
    required Widget child,
    required Color backgroundColor,
  }) {
    return _AutoStatusBarWidget(
      backgroundColor: backgroundColor,
      child: child,
    );
  }

  /// Configura la barra de estado para fondos claros (AppBar blanco/gris)
  static void setLightStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Iconos oscuros
        statusBarBrightness: Brightness.light, // Para iOS
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  /// Configura la barra de estado para fondos oscuros (fondo rojo/gradiente)
  static void setDarkStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Iconos claros
        statusBarBrightness: Brightness.dark, // Para iOS
        systemNavigationBarColor: Color(0xFFB71C1C),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  /// Configura automáticamente según el color de fondo
  static void setStatusBarForBackground(Color backgroundColor) {
    // Calcular la luminancia del color de fondo
    final luminance = backgroundColor.computeLuminance();

    // Si el fondo es claro (luminancia > 0.5), usar iconos oscuros
    // Si el fondo es oscuro (luminancia < 0.5), usar iconos claros
    if (luminance > 0.5) {
      setLightStatusBar();
    } else {
      setDarkStatusBar();
    }
  }

  /// Widget que automáticamente configura la barra de estado según el color de fondo
  static Widget withStatusBar({
    required Widget child,
    required Color backgroundColor,
  }) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _getSystemUIOverlayStyle(backgroundColor),
      child: child,
    );
  }

  /// Widget específico para screens con AppBar transparente y fondo rojo
  static Widget withAutoRedGradientStatusBar({required Widget child}) {
    return _AutoStatusBarWidget(
      backgroundColor: const Color(0xFFB4011B), // Fondo rojo
      child: child,
    );
  }

  static SystemUiOverlayStyle _getSystemUIOverlayStyle(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();

    if (luminance > 0.5) {
      // Fondo claro - iconos oscuros
      return const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      );
    } else {
      // Fondo oscuro - iconos claros
      return const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFFB71C1C),
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
  }
}

/// Widget privado que maneja automáticamente la configuración de la barra de estado
class _AutoStatusBarWidget extends StatefulWidget {
  final Widget child;
  final Color backgroundColor;

  const _AutoStatusBarWidget({
    required this.child,
    required this.backgroundColor,
  });

  @override
  State<_AutoStatusBarWidget> createState() => _AutoStatusBarWidgetState();
}

class _AutoStatusBarWidgetState extends State<_AutoStatusBarWidget> {
  @override
  void initState() {
    super.initState();
    // Configurar la barra de estado cuando se monta el widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemUIHelper.setStatusBarForBackground(widget.backgroundColor);
    });
  }

  @override
  void didUpdateWidget(_AutoStatusBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Actualizar si cambia el color de fondo
    if (oldWidget.backgroundColor != widget.backgroundColor) {
      SystemUIHelper.setStatusBarForBackground(widget.backgroundColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUIHelper._getSystemUIOverlayStyle(widget.backgroundColor),
      child: widget.child,
    );
  }
}
