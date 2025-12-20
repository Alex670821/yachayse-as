import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:usb_serial/usb_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:yachaysenas/infraestructure/service/UsbRobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/service/BluetoothRobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/localization/app_localizations.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';

// Colores minimalistas blanco/negro/gris
const Color backgroundColor = Color(0xFFF9F9F9); // blanco
const Color foregroundColor = Color(0xFF181818); // negro
const Color mutedTextColor = Color(0xFF616161); // gris
const Color buttonTextColor = Color(0xFFFFFFFF); // blanco

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  List<UsbDevice> _usbDevices = [];
  bool _showConnectScreen = false;
  late AnimationController _controller;

  // Bluetooth clásico
  List<BluetoothDevice> _btDevices = [];
  bool _isScanningBt = false;

  @override
  void initState() {
    super.initState();
    _loadDevices();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    setState(() => _isLoading = true);
    try {
      for (Permission permission in [
        Permission.bluetooth,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.location,
      ]) {
        PermissionStatus status = await permission.status;
        if (status.isPermanentlyDenied) {
          if (mounted) _showPermissionDialog(permission);
        } else if (status.isDenied) {
          await permission.request();
        }
      }
      try {
        _usbDevices = await UsbSerial.listDevices();
      } catch (_) {
        _usbDevices = [];
      }
      // Load paired Bluetooth devices at start
      try {
        _btDevices = await FlutterBluetoothSerial.instance.getBondedDevices();
      } catch (_) {
        _btDevices = [];
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  // Escanear dispositivos Bluetooth emparejados
  Future<void> _scanBluetoothDevices() async {
    setState(() {
      _isScanningBt = true;
      _btDevices = [];
    });
    try {
      _btDevices = await FlutterBluetoothSerial.instance.getBondedDevices();
    } catch (e) {
      _btDevices = [];
    }
    setState(() {
      _isScanningBt = false;
    });
  }

  void _showPermissionDialog(Permission permission) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Permiso requerido',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: foregroundColor)),
          content: Text(
            'La aplicación necesita acceso a ${_getPermissionName(permission)} para funcionar correctamente.',
            style: TextStyle(color: foregroundColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar',
                  style: TextStyle(color: foregroundColor)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Configuración',
                  style: TextStyle(color: foregroundColor)),
            ),
          ],
        );
      },
    );
  }

  String _getPermissionName(Permission permission) {
    switch (permission) {
      case Permission.bluetooth:
        return 'Bluetooth';
      case Permission.bluetoothConnect:
        return 'Conexión Bluetooth';
      case Permission.bluetoothScan:
        return 'Escaneo Bluetooth';
      case Permission.location:
        return 'Ubicación';
      default:
        return 'este permiso';
    }
  }

  Future<void> _connectAndNavigate(
      RobotConnectionService? service, String tipo) async {
    setState(() => _isLoading = true);
    if (service == null) {
      Navigator.pushReplacementNamed(
        context,
        '/sign_language',
        arguments: {
          'robotConnection': null,
          'startInWritingMode': false,
        },
      );
      setState(() => _isLoading = false);
      return;
    }
    _showSnack('${AppLocalizations.tryingToConnect} $tipo...');
    bool connected = await service.connect();
    if (connected) {
      _showSnack('${AppLocalizations.connectedSuccessfully} $tipo!');
      Navigator.pushReplacementNamed(
        context,
        '/sign_language',
        arguments: {
          'robotConnection': service,
          'startInWritingMode': false,
        },
      );
    } else {
      _showSnack('${AppLocalizations.connectionError} $tipo');
    }
    setState(() => _isLoading = false);
  }

  void _handleUsbConnect() {
    if (_usbDevices.isNotEmpty) {
      final service = UsbRobotConnectionService(device: _usbDevices.first);
      _connectAndNavigate(service, "USB");
    } else {
      _showSnack(AppLocalizations.noUsbDevices);
    }
  }

  void _handleBtConnect(BluetoothDevice device) async {
    final service = BluetoothRobotConnectionService(device: device);
    await _connectAndNavigate(service, "Bluetooth");
  }

  void _handleNoConnection() async {
    await _connectAndNavigate(null, "Sin conexión");
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            color: buttonTextColor,
            fontFamily: 'GeistSans',
          ),
        ),
        backgroundColor: foregroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  double responsiveFontSize(BuildContext context, double desktopSize,
      double tabletSize, double mobileSize) {
    double w = MediaQuery.of(context).size.width;
    if (w < 450) return mobileSize;
    if (w < 900) return tabletSize;
    return desktopSize;
  }

  @override
  Widget build(BuildContext context) {
    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: backgroundColor,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final double titleSize = responsiveFontSize(context, 86, 56, 38);
            final double subtitleSize = responsiveFontSize(context, 22, 18, 15);
            final double buttonWidth = constraints.maxWidth < 600 ? 140 : 170;
            final double cardWidth = constraints.maxWidth < 600 ? 130 : 170;

            return Stack(
              children: [
                Positioned(
                  top: 24,
                  right: 24,
                  child: _LanguageSelector(onChanged: () {
                    setState(() {});
                  }),
                ),
                Center(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ÚNICA universidad con su icono arriba
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                                color: mutedTextColor.withOpacity(0.19)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: foregroundColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text("AI",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        fontFamily: 'GeistSans')),
                              ),
                              const SizedBox(width: 10),
                              Text("Aprendizaje Inclusivo",
                                  style: TextStyle(
                                      color: foregroundColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      fontFamily: 'GeistSans')),
                            ],
                          ),
                        ),
                        SizedBox(
                            height: responsiveFontSize(context, 40, 28, 18)),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: 'GeistSans',
                              fontWeight: FontWeight.w400,
                              fontSize: titleSize,
                              color: foregroundColor,
                              letterSpacing: 0.5,
                            ),
                            children: [
                              TextSpan(text: "DPMTQLSM"),
                              TextSpan(
                                text: "-IA",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: foregroundColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                            height: responsiveFontSize(context, 28, 18, 12)),
                        Text(
                          "Aprende lenguaje de señas con tecnología innovadora",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: subtitleSize,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'GeistSans',
                          ),
                        ),
                        SizedBox(
                            height: responsiveFontSize(context, 55, 35, 25)),
                        SizedBox(
                          width: buttonWidth,
                          child: ElevatedButton(
                            onPressed: () =>
                                setState(() => _showConnectScreen = true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: foregroundColor,
                              foregroundColor: buttonTextColor,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 15, horizontal: 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Comenzar",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize:
                                        responsiveFontSize(context, 17, 15, 13),
                                    letterSpacing: 0.1,
                                    fontFamily: 'GeistSans',
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Icon(Icons.pan_tool_alt,
                                    size: 18, color: buttonTextColor), // Mano
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                            height: responsiveFontSize(context, 30, 20, 15)),
                        // KPIs REMOVIDOS de la primera vista (no mostrar cards de KPIs)
                        // NO HAY KPIs aquí
                      ],
                    ),
                  ),
                ),
                if (_showConnectScreen)
                  Positioned.fill(
                    child: Container(
                      color: backgroundColor,
                      child: _buildConnectionScreen(cardWidth),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildConnectionScreen(double cardWidth) {
    return Center(
      child: SingleChildScrollView(
        // Scrollable para pantallas pequeñas
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new,
                          color: foregroundColor, size: 22),
                      onPressed: () =>
                          setState(() => _showConnectScreen = false),
                    ),
                    _LanguageSelector(onChanged: () {
                      setState(() {});
                    }),
                  ],
                ),
              ),
              SizedBox(height: 12), // Menos espacio superior
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: 'GeistSans',
                    fontWeight: FontWeight.w400,
                    fontSize: responsiveFontSize(context, 30, 22, 15),
                    color: foregroundColor,
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(text: "¿Cómo deseas "),
                    TextSpan(
                      text: "conectarte?",
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: foregroundColor),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 7),
              Text(
                "Selecciona el método de conexión para tu dispositivo de práctica",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: responsiveFontSize(context, 16, 13, 11),
                  fontWeight: FontWeight.w400,
                  fontFamily: 'GeistSans',
                ),
              ),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _connectionCard(
                    icon: Icons.usb_rounded,
                    title: "USB",
                    subtitle: "Directo y estable",
                    color: foregroundColor,
                    badgeIcon: Icons.bolt,
                    badgeText: "Recomendado",
                    badgeColor: foregroundColor,
                    onTap: _handleUsbConnect,
                    loading: _isLoading,
                    cardWidth: cardWidth * 0.68, // Más pequeño
                    minCardHeight: 90,
                  ),
                  const SizedBox(width: 10),
                  _connectionCard(
                    icon: Icons.bluetooth_rounded,
                    title: "Bluetooth",
                    subtitle: "Inalámbrico",
                    color: mutedTextColor,
                    badgeIcon: Icons.wifi_tethering,
                    badgeText: "Bluetooth",
                    badgeColor: mutedTextColor,
                    onTap: _scanBluetoothDevices,
                    loading: _isLoading || _isScanningBt,
                    cardWidth: cardWidth * 0.68,
                    minCardHeight: 90,
                  ),
                ],
              ),
              SizedBox(height: 13),
              Column(
                children: [
                  if (_isScanningBt)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(foregroundColor),
                      ),
                    ),
                  if (!_isScanningBt && _btDevices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7.0),
                      child: Text(
                        "No se encontraron dispositivos emparejados. Pulsa en 'Bluetooth' para buscar.",
                        style: TextStyle(
                          color: mutedTextColor,
                          fontFamily: 'GeistSans',
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  if (_btDevices.isNotEmpty)
                    Column(
                      children: [
                        Text(
                          "Emparejados:",
                          style: TextStyle(
                            color: foregroundColor,
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSize(context, 14, 13, 11),
                            fontFamily: 'GeistSans',
                          ),
                        ),
                        ..._btDevices.map((d) => Card(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1,
                              child: ListTile(
                                leading: Icon(Icons.bluetooth,
                                    color: mutedTextColor),
                                title: Text(d.name ?? d.address,
                                    style: TextStyle(
                                        color: foregroundColor,
                                        fontFamily: 'GeistSans',
                                        fontWeight: FontWeight.w400)),
                                subtitle: Text(d.address,
                                    style: TextStyle(
                                        color: mutedTextColor,
                                        fontFamily: 'GeistSans',
                                        fontWeight: FontWeight.w400)),
                                trailing: ElevatedButton(
                                  child: Text("Conectar"),
                                  onPressed: () => _handleBtConnect(d),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: foregroundColor,
                                    foregroundColor: buttonTextColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                    minimumSize: Size(60, 32),
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                ],
              ),
              SizedBox(height: 11),
              ElevatedButton.icon(
                icon:
                    Icon(Icons.pan_tool_alt, color: buttonTextColor, size: 18),
                label: Text(
                  "Continuar sin conexión",
                  style: TextStyle(
                    fontSize: responsiveFontSize(context, 15, 14, 12),
                    fontWeight: FontWeight.bold,
                    color: buttonTextColor,
                    fontFamily: 'GeistSans',
                  ),
                ),
                onPressed: _handleNoConnection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: foregroundColor,
                  foregroundColor: buttonTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13)),
                  elevation: 0,
                  minimumSize: Size(170, 42),
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _connectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required IconData badgeIcon,
    required String badgeText,
    required Color badgeColor,
    required VoidCallback onTap,
    required bool loading,
    required double cardWidth,
    double minCardHeight = 100,
  }) {
    return SizedBox(
      width: cardWidth,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: BoxConstraints(minHeight: minCardHeight),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.06), blurRadius: 6),
            ],
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  loading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(color),
                            strokeWidth: 2,
                          ))
                      : Icon(icon, color: buttonTextColor, size: 14),
                ],
              ),
              SizedBox(height: 8),
              Text(title,
                  style: TextStyle(
                      color: foregroundColor,
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSize(context, 13, 12, 10),
                      fontFamily: 'GeistSans')),
              SizedBox(height: 2),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: mutedTextColor,
                      fontSize: responsiveFontSize(context, 11, 10, 9),
                      fontWeight: FontWeight.w400,
                      fontFamily: 'GeistSans')),
              SizedBox(height: 5),
              Container(
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withOpacity(0.16)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, color: badgeColor, size: 10),
                    const SizedBox(width: 4),
                    Text(badgeText,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: badgeColor,
                            fontSize: responsiveFontSize(context, 10, 10, 9),
                            fontFamily: 'GeistSans')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Language selector estilizado como en la imagen
class _LanguageSelector extends StatefulWidget {
  final VoidCallback? onChanged;
  const _LanguageSelector({Key? key, this.onChanged}) : super(key: key);
  @override
  State<_LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<_LanguageSelector> {
  @override
  Widget build(BuildContext context) {
    final isSpanish = AppLocalizations.currentLanguage == AppLanguage.spanish;
    final isQuechua = AppLocalizations.currentLanguage == AppLanguage.quechua;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: mutedTextColor.withOpacity(0.17)),
        boxShadow: [
          BoxShadow(
            color: mutedTextColor.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          Icon(Icons.language, color: mutedTextColor, size: 18),
          const SizedBox(width: 10),
          _langButton("ES", selected: isSpanish, onTap: () {
            AppLocalizations.setLanguage(AppLanguage.spanish);
            widget.onChanged?.call();
          }),
          const SizedBox(width: 4),
          _langButton("QU", selected: isQuechua, onTap: () {
            AppLocalizations.setLanguage(AppLanguage.quechua);
            widget.onChanged?.call();
          }),
        ],
      ),
    );
  }

  Widget _langButton(String text,
      {required bool selected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? foregroundColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? buttonTextColor : foregroundColor,
            fontWeight: FontWeight.w600,
            fontSize: 15,
            fontFamily: 'GeistSans',
          ),
        ),
      ),
    );
  }
}
