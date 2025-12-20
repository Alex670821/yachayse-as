import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:record/record.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/service/excel_dataset_service.dart';
import 'package:yachaysenas/infraestructure/service/sign_movement.dart';
import 'package:yachaysenas/presentation/home/screens/settings_screen.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';
import 'package:yachaysenas/ui/responsive_helper.dart';

// Colores blanco/negro/gris minimalista
const Color backgroundColor = Color(0xFFF9F9F9); // blanco
const Color foregroundColor = Color(0xFF181818); // negro
const Color mutedTextColor = Color(0xFF616161); // gris

double _scaled(
    BuildContext context, double desktop, double tablet, double mobile) {
  double w = MediaQuery.of(context).size.width;
  if (w < 450) return mobile;
  if (w < 900) return tablet;
  return desktop;
}

class SignLanguageScreen extends StatefulWidget {
  final RobotConnectionService? robotConnection;
  final bool startInWritingMode;
  const SignLanguageScreen({
    super.key,
    required this.robotConnection,
    this.startInWritingMode = false,
  });

  @override
  State<SignLanguageScreen> createState() => _SignLanguageScreenState();
}

class _SignLanguageScreenState extends State<SignLanguageScreen> {
  late final ExcelDatasetService _datasetService;
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isDatasetLoaded = false;
  bool _isListening = false;
  bool _isProcessing = false;
  bool _canExecuteGesture = false;
  bool _gestureExecuted = false;

  String _spanishText = '';
  String _quechuaText = '';
  String _recognizedItem = '';
  String _status = "Habla en español o escribe texto para traducir.";
  List<SignMovement>? _currentMovements;
  String? _currentImagePath;
  bool _showResultCard = false;

  final TextEditingController _textController = TextEditingController();

  // Feedback modal variables
  bool _showFeedback = false;
  String _feedbackMessage = '';
  bool _feedbackIsError = false;

  void _showModalFeedback(String message,
      {bool isError = false, int durationSec = 3}) {
    setState(() {
      _showFeedback = true;
      _feedbackMessage = message;
      _feedbackIsError = isError;
    });
    Future.delayed(Duration(seconds: durationSec), () {
      if (mounted) setState(() => _showFeedback = false);
    });
  }

  @override
  void initState() {
    super.initState();
    _datasetService = ExcelDatasetService();
    _initServices();
  }

  Future<void> _initServices() async {
    await _loadDataset();
  }

  Future<void> _loadDataset() async {
    try {
      await _datasetService.loadExcelDataset();
      setState(() {
        _isDatasetLoaded = true;
      });
    } catch (e) {
      _showModalFeedback("Error al cargar dataset: $e", isError: true);
    }
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) async {
          if (status == "done" && _spanishText.isNotEmpty) {
            setState(() {
              _status = "Traduciendo...";
            });
            await _sendTextToApi(_spanishText);
          }
        },
        onError: (val) => print('onError: $val'),
      );
      if (available) {
        setState(() {
          _isListening = true;
          _spanishText = '';
        });
        _speech.listen(
          listenMode: stt.ListenMode.dictation,
          onResult: (val) async {
            if (val.finalResult) {
              setState(() {
                _spanishText = val.recognizedWords;
                _status = "Texto capturado.";
              });
              await _sendTextToApi(_spanishText);
              setState(() {
                _isListening = false;
              });
              _speech.stop();
            } else {
              setState(() {
                _spanishText = val.recognizedWords;
                _status = "Reconociendo...";
              });
            }
          },
          localeId: "es_EC",
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
      if (_spanishText.isNotEmpty) {
        setState(() {
          _status = "Traduciendo...";
        });
        await _sendTextToApi(_spanishText);
      }
    }
  }

  Future<void> _sendMovementsToRobotArmSimultaneous(
      List<SignMovement> movements) async {
    if (widget.robotConnection == null ||
        !widget.robotConnection!.isConnected) {
      _showModalFeedback("No hay conexión con el brazo robótico.",
          isError: true);
      return;
    }
    try {
      await widget.robotConnection!.sendAllAnglesSimultaneous(movements);
      _showModalFeedback("¡Movimientos enviados al brazo (simultáneo)!",
          isError: false);
      setState(() {
        _gestureExecuted = true;
        _canExecuteGesture = false;
      });
    } catch (e) {
      _showModalFeedback("Error enviando movimientos simultáneos: $e",
          isError: true);
    }
  }

  Future<void> _sendTextToApi(String text) async {
    setState(() => _status = "Traduciendo...");
    try {
      final response = await http.post(
        Uri.parse("http://172.18.79.112:5000/traducir"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"texto": text}),
      );
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        setState(() {
          _quechuaText = jsonResp["traduccion"] ?? "";
          _status = "Traducción lista";
          _showResultCard = true;
        });
        await _processRecognizedItem(_quechuaText);
      } else {
        String errorMsg = "Error al traducir: ";
        try {
          final errorResp = jsonDecode(response.body);
          errorMsg += errorResp["error"] ?? response.body.toString();
        } catch (e) {
          errorMsg += response.body.toString();
        }
        _showModalFeedback(errorMsg, isError: true);
        setState(() {
          _quechuaText = "";
          _currentMovements = null;
          _currentImagePath = null;
          _canExecuteGesture = false;
          _gestureExecuted = false;
          _showResultCard = false;
        });
      }
    } catch (e) {
      _showModalFeedback(
          "No se pudo conectar con la API. Verifica la red o el servidor.",
          isError: true);
      setState(() {
        _quechuaText = "";
        _currentMovements = null;
        _currentImagePath = null;
        _canExecuteGesture = false;
        _gestureExecuted = false;
        _showResultCard = false;
      });
    }
  }

  Future<void> _sendTextInputToApi() async {
    final inputText = _textController.text.trim();
    if (inputText.isEmpty) {
      _showModalFeedback("Por favor escribe algún texto para traducir.",
          isError: true);
      return;
    }
    setState(() {
      _spanishText = inputText;
      _status = "Traduciendo...";
    });
    await _sendTextToApi(inputText);
  }

  Future<void> _processRecognizedItem(String item) async {
    final signData = _datasetService.getSignForItem(item);
    setState(() {
      _currentMovements = signData?.movements;
      _currentImagePath = signData?.imagePath;
      _canExecuteGesture = signData != null && signData.movements.isNotEmpty;
      _gestureExecuted = false;
      _recognizedItem = item;
    });
    if (signData == null) {
      _showModalFeedback(
          "No se encontró gesto ni imagen para: '$item'. Solo se muestra la traducción.",
          isError: false);
      setState(() {
        _currentImagePath = null;
        _currentMovements = null;
        _canExecuteGesture = false;
        _gestureExecuted = false;
      });
      return;
    }
    _showModalFeedback("¡Traducción y gesto encontrados!", isError: false);
  }

  Future<void> _sendMovementsToRobotArm(List<SignMovement> movements) async {
    if (widget.robotConnection == null ||
        !widget.robotConnection!.isConnected) {
      _showModalFeedback("No hay conexión con el brazo robótico.",
          isError: true);
      return;
    }
    for (final mov in movements) {
      await widget.robotConnection!
          .sendCommand(mov.servoId, mov.angle, delayMs: 50);
      await Future.delayed(const Duration(milliseconds: 50));
    }
    _showModalFeedback("¡Movimientos enviados al brazo!", isError: false);
    setState(() {
      _gestureExecuted = true;
      _canExecuteGesture = false;
    });
  }

  Future<void> _resetServosToInitial() async {
    if (widget.robotConnection == null ||
        !widget.robotConnection!.isConnected) {
      _showModalFeedback("No hay conexión con el brazo robótico.",
          isError: true);
      return;
    }

    // Configuración segura: min, inicial, max para cada servo
    final servoConfig = [
      {'min': 15, 'initial': 135, 'max': 135}, // 1
      {'min': 24, 'initial': 144, 'max': 144}, // 2
      {'min': 24, 'initial': 144, 'max': 144}, // 3
      {'min': 32, 'initial': 142, 'max': 142}, // 4
      {'min': 65, 'initial': 130, 'max': 130}, // 5
      {'min': 50, 'initial': 130, 'max': 130}, // 6
      {'min': 52, 'initial': 120, 'max': 120}, // 7
      {'min': 40, 'initial': 145, 'max': 145}, // 8
      {'min': 50, 'initial': 135, 'max': 135}, // 9
      {'min': 70, 'initial': 130, 'max': 130}, // 10
      {'min': 24, 'initial': 50, 'max': 140}, // 11
      {'min': 56, 'initial': 90, 'max': 126}, // 12
      {'min': 64, 'initial': 90, 'max': 112}, // 13
      {'min': 70, 'initial': 100, 'max': 126}, // 14
      {'min': 0, 'initial': 90, 'max': 180}, // 15
    ];

    for (int i = 0; i < servoConfig.length; i++) {
      final servoId = i + 1;
      final min = servoConfig[i]['min']!;
      final max = servoConfig[i]['max']!;
      var angle = servoConfig[i]['initial']!;
      // Seguridad: nunca fuera de rango
      if (angle < min) angle = min;
      if (angle > max) angle = max;
      await widget.robotConnection!.sendCommand(servoId, angle, delayMs: 50);
      await Future.delayed(const Duration(milliseconds: 50));
    }

    _showModalFeedback("¡Servos regresados a posición inicial!",
        isError: false);
    setState(() {
      _gestureExecuted = false;
      _canExecuteGesture = false;
      _spanishText = '';
      _recognizedItem = '';
      _currentMovements = null;
      _currentImagePath = null;
      _quechuaText = '';
      _showResultCard = false;
      _textController.clear();
    });
  }

  Widget _buildResultCard(BuildContext context) {
    final s = (double v) => ResponsiveHelper.getScaledValue(context, v);
    return AnimatedOpacity(
      opacity: (_spanishText.isNotEmpty || _quechuaText.isNotEmpty) ? 1 : 0,
      duration: Duration(milliseconds: 350),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: s(13), bottom: s(11)),
        padding: EdgeInsets.symmetric(horizontal: s(16), vertical: s(18)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: foregroundColor.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
          border: Border.all(color: mutedTextColor.withOpacity(0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Traducción",
              style: TextStyle(
                fontSize: s(18),
                fontWeight: FontWeight.bold,
                color: foregroundColor,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: s(10)),
            Row(
              children: [
                Icon(Icons.translate, color: mutedTextColor, size: s(18)),
                SizedBox(width: 8),
                Text(
                  "Español",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: s(14),
                    color: foregroundColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: mutedTextColor.withOpacity(0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _spanishText,
                style: TextStyle(
                  fontSize: s(15),
                  color: foregroundColor,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'GeistSans',
                ),
              ),
            ),
            SizedBox(height: 7),
            Row(
              children: [
                Icon(Icons.language, color: mutedTextColor, size: s(18)),
                SizedBox(width: 8),
                Text(
                  "Quechua",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: s(14),
                    color: foregroundColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: mutedTextColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _quechuaText,
                style: TextStyle(
                  fontSize: s(15),
                  color: foregroundColor,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'GeistSans',
                ),
              ),
            ),
            if (_currentImagePath != null)
              Column(
                children: [
                  SizedBox(height: s(11)),
                  Row(
                    children: [
                      Icon(Icons.image, color: foregroundColor, size: s(17)),
                      SizedBox(width: 7),
                      Text(
                        "Imagen asociada",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: s(13),
                          color: foregroundColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: mutedTextColor.withOpacity(0.08),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Image.asset(
                      _currentImagePath!,
                      width: s(140),
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            SizedBox(height: s(13)),
            if (_canExecuteGesture && !_gestureExecuted) ...[
              ElevatedButton.icon(
                icon: Icon(Icons.play_arrow, color: Colors.white, size: s(19)),
                label: Text(
                  "Ejecutar gesto (uno por uno)",
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: s(15)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: foregroundColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13)),
                  padding:
                      EdgeInsets.symmetric(horizontal: s(18), vertical: s(12)),
                  elevation: 0,
                ),
                onPressed: _isProcessing
                    ? null
                    : () async {
                        setState(() {
                          _isProcessing = true;
                        });
                        await _sendMovementsToRobotArm(_currentMovements!);
                        setState(() {
                          _isProcessing = false;
                        });
                      },
              ),
              SizedBox(height: 8),
              ElevatedButton.icon(
                icon: Icon(Icons.flash_on, color: Colors.white, size: s(19)),
                label: Text(
                  "Ejecutar gesto (simultáneo)",
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: s(15)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13)),
                  padding:
                      EdgeInsets.symmetric(horizontal: s(18), vertical: s(12)),
                  elevation: 0,
                ),
                onPressed: _isProcessing
                    ? null
                    : () async {
                        setState(() {
                          _isProcessing = true;
                        });
                        await _sendMovementsToRobotArmSimultaneous(
                            _currentMovements!);
                        setState(() {
                          _isProcessing = false;
                        });
                      },
              ),
            ],
            if (_gestureExecuted)
              Column(
                children: [
                  SizedBox(height: s(10)),
                  OutlinedButton.icon(
                    icon: Icon(Icons.restart_alt,
                        color: mutedTextColor, size: s(18)),
                    label: Text("Regresar a posición inicial",
                        style: TextStyle(
                            color: mutedTextColor,
                            fontWeight: FontWeight.bold,
                            fontSize: s(13))),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: mutedTextColor, width: 1.3),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      backgroundColor: mutedTextColor.withOpacity(0.13),
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () async {
                            setState(() {
                              _isProcessing = true;
                            });
                            await _resetServosToInitial();
                            setState(() {
                              _isProcessing = false;
                            });
                          },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = (double v) => ResponsiveHelper.getScaledValue(context, v);

    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: backgroundColor,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(s(54)),
          child: AppBar(
            backgroundColor: Colors.white,
            elevation: 1.5,
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: Text(
              "DPMTQLSM-IA",
              style: TextStyle(
                fontSize: s(23),
                fontWeight: FontWeight.w900,
                color: foregroundColor,
                fontFamily: 'GeistSans',
                letterSpacing: 1.8,
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new,
                  color: foregroundColor, size: s(21)),
              tooltip: "Volver",
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.settings, color: foregroundColor, size: s(23)),
                tooltip: "Configuración",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsScreen(
                        robotConnection: widget.robotConnection,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(width: 10),
            ],
          ),
        ),
        body: !_isDatasetLoaded
            ? const Center(
                child: CircularProgressIndicator(color: mutedTextColor))
            : Stack(
                children: [
                  SingleChildScrollView(
                    child: Center(
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: 520,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: s(18), vertical: s(20)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Botones grabar y escribir
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    icon: Icon(
                                        _isListening ? Icons.stop : Icons.mic,
                                        color: Colors.white,
                                        size: s(17)),
                                    label: Text(
                                      _isListening ? "Detener" : "Grabar voz",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: s(13)),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: foregroundColor,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: s(14), vertical: s(9)),
                                    ),
                                    onPressed: () async {
                                      if (_isListening) {
                                        _speech.stop();
                                        setState(() => _isListening = false);
                                      } else {
                                        await _listen();
                                      }
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: s(10)),
                              // Campo para digitar texto
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                    horizontal: s(12), vertical: s(7)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: mutedTextColor.withOpacity(0.12)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: mutedTextColor.withOpacity(0.07),
                                      blurRadius: 8,
                                    )
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _textController,
                                        style: TextStyle(
                                          color: foregroundColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: s(14),
                                          fontFamily: 'GeistSans',
                                        ),
                                        decoration: InputDecoration(
                                          hintText:
                                              "Escribe el texto para traducir...",
                                          hintStyle: TextStyle(
                                            color: mutedTextColor,
                                            fontSize: s(13),
                                            fontFamily: 'GeistSans',
                                          ),
                                          border: InputBorder.none,
                                        ),
                                        onSubmitted: (_) =>
                                            _sendTextInputToApi(),
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      icon: Icon(Icons.send,
                                          color: Colors.white, size: s(16)),
                                      label: Text(
                                        "Enviar",
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: s(13)),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: foregroundColor,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: s(12), vertical: s(7)),
                                      ),
                                      onPressed: _sendTextInputToApi,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(10)),
                              // Mensaje de estado
                              Text(_status,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: s(15),
                                      color: mutedTextColor,
                                      fontWeight: FontWeight.w500)),
                              SizedBox(height: s(9)),
                              // Card de resultados/traducción y acción
                              _buildResultCard(context),
                              // Logo UCACUE en la parte inferior (centrado)
                              SizedBox(height: s(30)),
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
                      ),
                    ),
                  ),
                  // Feedback bar real time
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 350),
                    curve: Curves.easeOut,
                    bottom: _showFeedback ? 24 : -80,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Center(
                        child: AnimatedOpacity(
                          duration: Duration(milliseconds: 350),
                          opacity: _showFeedback ? 1 : 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                              boxShadow: [
                                BoxShadow(
                                  color: foregroundColor.withOpacity(0.12),
                                  blurRadius: 14,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                              border: Border.all(
                                  color: mutedTextColor.withOpacity(0.18),
                                  width: 1),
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
                                fontSize: _scaled(context, 16, 14, 12),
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
