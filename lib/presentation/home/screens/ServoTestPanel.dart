import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/service/excel_dataset_service.dart';

// Grayscale palette (UX: black, white, gray)
const Color primaryBlack = Color(0xFF212121);
const Color accentGray = Color(0xFFBDBDBD);
const Color backgroundWhite = Color(0xFFFFFFFF);
const Color backgroundGray = Color(0xFFF5F5F5);

const Map<int, int> servoMins = {
  1: 15,
  2: 24,
  3: 24,
  4: 32,
  5: 65,
  6: 50,
  7: 52,
  8: 40,
  9: 50,
  10: 70,
  11: 24,
  12: 56,
  13: 64,
  14: 70,
  15: 0,
};
const Map<int, int> servoInitials = {
  1: 135,
  2: 144,
  3: 144,
  4: 142,
  5: 130,
  6: 130,
  7: 120,
  8: 145,
  9: 135,
  10: 130,
  11: 50,
  12: 90,
  13: 90,
  14: 100,
  15: 90,
};
const Map<int, int> servoMaxs = {
  1: 135,
  2: 144,
  3: 144,
  4: 142,
  5: 130,
  6: 130,
  7: 120,
  8: 145,
  9: 135,
  10: 130,
  11: 140,
  12: 126,
  13: 112,
  14: 126,
  15: 180,
};

class ServoTestPanel extends StatefulWidget {
  final void Function(int servo, double angle) onMove;
  final RobotConnectionService robotConnection;
  final ExcelDatasetService datasetService;

  const ServoTestPanel({
    Key? key,
    required this.onMove,
    required this.robotConnection,
    required this.datasetService,
  }) : super(key: key);

  @override
  State<ServoTestPanel> createState() => _ServoTestPanelState();
}

class _ServoTestPanelState extends State<ServoTestPanel> {
  final Map<int, double> _servoAngles = {for (var i = 1; i <= 15; i++) i: 90};
  final Map<int, Timer?> _debounceTimers = {
    for (var i = 1; i <= 15; i++) i: null
  };
  final TextEditingController _palabraController = TextEditingController();
  final TextEditingController _secuenciaController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    for (int i = 1; i <= 15; i++) {
      _servoAngles[i] = (servoInitials[i] ?? 90).toDouble();
    }
  }

  @override
  void dispose() {
    _palabraController.dispose();
    _secuenciaController.dispose();
    _debounceTimers.values.forEach((timer) => timer?.cancel());
    super.dispose();
  }

  double responsiveFontSize(
      BuildContext context, double desktop, double tablet, double mobile) {
    double w = MediaQuery.of(context).size.width;
    if (w < 450) return mobile;
    if (w < 900) return tablet;
    return desktop;
  }

  double responsivePadding(
      BuildContext context, double desktop, double tablet, double mobile) {
    double w = MediaQuery.of(context).size.width;
    if (w < 450) return mobile;
    if (w < 900) return tablet;
    return desktop;
  }

  void _onSliderChanged(int servo, double value) {
    setState(() => _servoAngles[servo] = value);
    _debounceTimers[servo]?.cancel();
    _debounceTimers[servo] = Timer(const Duration(milliseconds: 30), () {
      try {
        widget.onMove(servo, value);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.usb_off, color: Colors.white),
                const SizedBox(width: 10),
                const Expanded(child: Text("Robot desconectado.")),
                TextButton(
                  child: const Text(
                    "Reconectar",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () async {
                    try {
                      await widget.robotConnection.connect();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("¡Reconectado con éxito!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (err) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("No se pudo reconectar: $err"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            backgroundColor: primaryBlack,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    });
  }

  Future<void> _resetAllToInitials() async {
    await widget.robotConnection.resetToInitial();
    setState(() {
      for (int i = 1; i <= 15; i++) {
        _servoAngles[i] = (servoInitials[i] ?? 90).toDouble();
      }
    });
  }

  Future<void> _guardarGestoEnExcel() async {
    final palabra = _palabraController.text.trim();
    final secuencia = _secuenciaController.text.trim();
    if (palabra.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Debes escribir una palabra",
              style: TextStyle(color: primaryBlack)),
          backgroundColor: accentGray,
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final angles = List.generate(15, (i) => _servoAngles[i + 1]!.round());
      await widget.datasetService.saveGestureToExcel(
        palabra,
        angles,
        secuenciaJson: secuencia.isEmpty ? null : secuencia,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('¡Gesto guardado para "$palabra"!',
                style: TextStyle(color: Colors.white)),
            backgroundColor: primaryBlack),
      );
      _palabraController.clear();
      _secuenciaController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error guardando: $e',
                style: TextStyle(color: Colors.white)),
            backgroundColor: primaryBlack),
      );
    }
    setState(() => _isSaving = false);
  }

  void _showSecuenciaHelp() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: backgroundGray,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Formato de secuencia",
            style: TextStyle(
                color: primaryBlack,
                fontWeight: FontWeight.bold,
                fontFamily: 'GeistSans')),
        content: SingleChildScrollView(
          child: Text("""Puedes ingresar una lista de pasos en formato JSON. 
Cada paso es un objeto con los servos y delay a esperar.

Ejemplo:
[
  {"1": 90, "2": 100, "3": 120, "delay": 700},
  {"1": 40, "2": 80, "3": 100, "delay": 500}
]

- Los números ("1", "2", ...) son los servos.
- "delay" es el tiempo en milisegundos antes del siguiente paso.
- Si no necesitas secuencia, deja en blanco.
""", style: TextStyle(fontFamily: 'GeistSans', color: primaryBlack)),
        ),
        actions: [
          TextButton(
              child: Text("Entendido",
                  style: TextStyle(
                      color: primaryBlack,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'GeistSans')),
              onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final double titleSize = responsiveFontSize(context, 23, 20, 17);
      final double labelSize = responsiveFontSize(context, 16, 15, 13);
      final double servoLabelSize = responsiveFontSize(context, 16, 14, 12);
      final double valueLabelSize = responsiveFontSize(context, 15, 13, 11);
      final double inputSize = responsiveFontSize(context, 16, 15, 13);
      final double panelPaddingV = responsivePadding(context, 28, 18, 10);
      final double panelPaddingH = responsivePadding(context, 20, 10, 4);
      final double itemSpacing = responsivePadding(context, 12, 8, 5);
      final double sliderLabelWidth = responsivePadding(context, 90, 72, 56);

      return Container(
        decoration: BoxDecoration(
          color: backgroundWhite,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: accentGray.withOpacity(0.13), blurRadius: 28)
          ],
        ),
        padding: EdgeInsets.symmetric(
            vertical: panelPaddingV, horizontal: panelPaddingH),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Panel de test de servos",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'GeistSans',
                        fontSize: titleSize,
                        color: primaryBlack,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _resetAllToInitials,
                    style: TextButton.styleFrom(
                      foregroundColor: primaryBlack,
                      textStyle: TextStyle(
                          fontWeight: FontWeight.w600, fontFamily: 'GeistSans'),
                    ),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text("Inicial"),
                  ),
                ],
              ),
              Padding(
                padding:
                    EdgeInsets.symmetric(vertical: itemSpacing, horizontal: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _palabraController,
                        decoration: InputDecoration(
                          labelText: "Palabra para guardar",
                          labelStyle: TextStyle(
                              color: primaryBlack,
                              fontFamily: 'GeistSans',
                              fontWeight: FontWeight.bold,
                              fontSize: labelSize),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: accentGray.withOpacity(0.09),
                        ),
                        style: TextStyle(
                            fontFamily: 'GeistSans',
                            fontSize: inputSize,
                            color: primaryBlack),
                      ),
                    ),
                    SizedBox(width: itemSpacing),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: Text("Guardar gesto",
                          style: TextStyle(
                              fontFamily: 'GeistSans',
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: labelSize)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlack,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 8,
                      ),
                      onPressed: _isSaving ? null : _guardarGestoEnExcel,
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                    EdgeInsets.symmetric(vertical: itemSpacing, horizontal: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _secuenciaController,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: "Secuencia (opcional)",
                          labelStyle: TextStyle(
                              color: primaryBlack,
                              fontFamily: 'GeistSans',
                              fontWeight: FontWeight.bold,
                              fontSize: labelSize),
                          hintText:
                              '[{"1":90,"2":100,"delay":700},{"1":40,"2":80,"delay":500}]',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: accentGray.withOpacity(0.09),
                        ),
                        style: TextStyle(
                            fontFamily: 'GeistSans',
                            fontSize: inputSize,
                            color: primaryBlack),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: accentGray),
                      tooltip: "¿Cómo escribir la secuencia?",
                      onPressed: _showSecuenciaHelp,
                    ),
                  ],
                ),
              ),
              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 15,
                itemBuilder: (context, idx) {
                  final servo = idx + 1;
                  final min = servoMins[servo] ?? 0;
                  final max = servoMaxs[servo] ?? 180;
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: itemSpacing / 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: sliderLabelWidth,
                          child: Text('Servo $servo',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: servoLabelSize,
                                  color: primaryBlack,
                                  fontFamily: 'GeistSans')),
                        ),
                        Expanded(
                          child: Slider(
                            value: _servoAngles[servo]!
                                .clamp(min.toDouble(), max.toDouble()),
                            min: min.toDouble(),
                            max: max.toDouble(),
                            divisions: (max - min) > 0 ? (max - min) : 1,
                            activeColor: accentGray,
                            inactiveColor: accentGray.withOpacity(0.35),
                            onChanged: (val) => _onSliderChanged(servo, val),
                          ),
                        ),
                        SizedBox(
                          width: 46,
                          child: Text('${_servoAngles[servo]!.toInt()}°',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: valueLabelSize,
                                  color: primaryBlack,
                                  fontFamily: 'GeistSans')),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}
