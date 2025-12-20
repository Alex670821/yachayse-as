import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/service/excel_dataset_service.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';
import 'ServoTestPanel.dart';

// Helpers responsivos
double _scaled(
    BuildContext context, double desktop, double tablet, double mobile) {
  double w = MediaQuery.of(context).size.width;
  if (w < 450) return mobile;
  if (w < 900) return tablet;
  return desktop;
}

double _font(
    BuildContext context, double desktop, double tablet, double mobile) {
  double w = MediaQuery.of(context).size.width;
  if (w < 450) return mobile;
  if (w < 900) return tablet;
  return desktop;
}

// Colores blanco/negro/gris minimalista
const Color backgroundColor = Color(0xFFF9F9F9); // blanco
const Color foregroundColor = Color(0xFF181818); // negro
const Color mutedTextColor = Color(0xFF616161); // gris
const Color modalBgColor = Color(0xFFEFEFEF); // gris claro para modal feedback

class ServoTestScreen extends StatefulWidget {
  final RobotConnectionService? robotConnection;
  const ServoTestScreen({Key? key, required this.robotConnection})
      : super(key: key);

  @override
  State<ServoTestScreen> createState() => _ServoTestScreenState();
}

class _ServoTestScreenState extends State<ServoTestScreen> {
  bool _showNoConexionFeedback = false;
  String _feedbackMessage = '';

  Timer? _feedbackTimer;
  bool _lastConnectionState = true;

  @override
  void initState() {
    super.initState();
    // Start connection monitoring
    _lastConnectionState = widget.robotConnection?.isConnected ?? false;
    _startConnectionMonitor();
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  // Monitorea el estado de conexión cada segundo
  void _startConnectionMonitor() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentConnection = widget.robotConnection?.isConnected ?? false;
      if (_lastConnectionState != currentConnection) {
        _lastConnectionState = currentConnection;
        if (!currentConnection) {
          _showFeedback('No hay conexión con el brazo robótico.');
        }
      }
    });
  }

  void _showFeedback(String message) {
    setState(() {
      _showNoConexionFeedback = true;
      _feedbackMessage = message;
    });
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showNoConexionFeedback = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final datasetService = ExcelDatasetService();
    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: foregroundColor,
      child: Scaffold(
        backgroundColor: backgroundColor,
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // Fondo blur animado en blanco/gris
            Positioned(
              top: _scaled(context, 60, 38, 24),
              left: _scaled(context, 40, 28, 12),
              child: Container(
                width: _scaled(context, 180, 120, 75),
                height: _scaled(context, 180, 120, 75),
                decoration: BoxDecoration(
                  color: mutedTextColor.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
                  child: Container(),
                ),
              ),
            ),
            Positioned(
              bottom: _scaled(context, 60, 38, 24),
              right: _scaled(context, 40, 28, 12),
              child: Container(
                width: _scaled(context, 140, 90, 55),
                height: _scaled(context, 140, 90, 55),
                decoration: BoxDecoration(
                  color: foregroundColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
                  child: Container(),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Encabezado simple
                  Padding(
                    padding: EdgeInsets.only(
                        top: _scaled(context, 30, 22, 16),
                        bottom: _scaled(context, 8, 6, 4)),
                    child: Center(
                      child: Text(
                        "Panel de test de Servos",
                        style: TextStyle(
                          fontFamily: 'GeistSans',
                          fontWeight: FontWeight.bold,
                          fontSize: _font(context, 28, 22, 16),
                          color: foregroundColor,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: widget.robotConnection == null
                        ? Container()
                        : ServoTestPanel(
                            robotConnection: widget.robotConnection!,
                            datasetService: datasetService,
                            onMove: (servo, angle) async {
                              try {
                                if (widget.robotConnection!.isConnected ??
                                    false) {
                                  await widget.robotConnection!
                                      .testServo(servo, angle);
                                } else {
                                  _showFeedback(
                                      'No hay conexión con el brazo robótico.');
                                }
                              } catch (e) {
                                _showFeedback(
                                    'Error comunicando con el robot: $e');
                              }
                            },
                          ),
                  ),
                  // Footer logo UCACUE
                  Padding(
                    padding: EdgeInsets.only(
                        bottom: _scaled(context, 24, 16, 8),
                        top: _scaled(context, 18, 12, 8)),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/images/logo_ucacue.svg',
                        height: _scaled(context, 32, 26, 16),
                        colorFilter: const ColorFilter.mode(
                          foregroundColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Modal feedback en tiempo real
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              bottom: _showNoConexionFeedback ? 24 : -80,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 350),
                    opacity: _showNoConexionFeedback ? 1 : 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: modalBgColor,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: foregroundColor.withOpacity(0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: mutedTextColor.withOpacity(0.18),
                          width: 1,
                        ),
                      ),
                      padding: EdgeInsets.symmetric(
                          vertical: _scaled(context, 15, 12, 7),
                          horizontal: _scaled(context, 24, 18, 9)),
                      margin: EdgeInsets.symmetric(
                          horizontal: _scaled(context, 18, 12, 6)),
                      child: Text(
                        _feedbackMessage,
                        style: TextStyle(
                          color: foregroundColor,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'GeistSans',
                          fontSize: _font(context, 16, 14, 12),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
