import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'sign_language_screen.dart';
import 'ServoTestScreen.dart';
import 'package:yachaysenas/presentation/home/screens/DictionaryScreen.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';

// Paleta moderna adaptada de tu Tailwind/Next.js
const Color primaryCharcoal = Color(0xFF2B2B2B); // oklch(0.25 0 0)
const Color accentSage = Color(0xFF7EBE91); // oklch(0.65 0.08 150)
const Color backgroundSoft = Color(0xFFF7F7FA); // oklch(0.99 0 0)
const Color foregroundText = Color(0xFF242424); // oklch(0.15 0 0)
const Color secondaryWarmGrey = Color(0xFFECECEC); // oklch(0.88 0.005 60)
const Color mutedGrey = Color(0xFFF3F5F9); // oklch(0.96 0.005 60)
const Color accentLavender = Color(0xFFD6B4FC);

class MainConnectedScreen extends StatelessWidget {
  final RobotConnectionService? robotConnection;

  const MainConnectedScreen({Key? key, required this.robotConnection})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Todo cabe en una sola pantalla (LayoutBuilder para limitar el tamaño)
    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: backgroundSoft,
      child: Scaffold(
        backgroundColor: backgroundSoft,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Stack(
            children: [
              Positioned(
                top: -40,
                left: -30,
                child: _blurCircle(primaryCharcoal.withOpacity(0.11), 120),
              ),
              Positioned(
                top: 10,
                right: -30,
                child: _blurCircle(accentSage.withOpacity(0.09), 90),
              ),
              AppBar(
                backgroundColor: Colors.white.withOpacity(0.86),
                elevation: 0,
                centerTitle: true,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/ucacue_logo.png",
                      width: 32,
                      height: 32,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 10),
                    ShaderMask(
                      shaderCallback: (rect) => LinearGradient(
                        colors: [primaryCharcoal, accentSage, accentLavender],
                      ).createShader(rect),
                      child: Text(
                        "DPMTQLSM-IA",
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'GeistSans',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: Container(
                    color: accentLavender.withOpacity(0.48),
                    height: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: LayoutBuilder(builder: (context, constraints) {
          return Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 600,
                maxHeight: constraints.maxHeight,
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 80,
                    left: 40,
                    child: _blurCircle(accentLavender.withOpacity(0.15), 120),
                  ),
                  Positioned(
                    bottom: 40,
                    right: 40,
                    child: _blurCircle(mutedGrey.withOpacity(0.13), 90),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _mainButton(
                            context: context,
                            icon: Icons.pan_tool_alt_rounded,
                            text: "Traducir y Controlar",
                            gradient: [primaryCharcoal, accentSage],
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SignLanguageScreen(
                                      robotConnection: robotConnection),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          _mainButton(
                            context: context,
                            icon: Icons.menu_book_rounded,
                            text: "Diccionario",
                            gradient: [accentSage, accentLavender],
                            outlined: true,
                            borderColor: accentSage,
                            textColor: accentSage,
                            iconColor: accentSage,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const DictionaryScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          _mainButton(
                            context: context,
                            icon: Icons.settings_applications_rounded,
                            text: "Panel de Test de Servos",
                            gradient: [accentLavender, foregroundText],
                            outlined: true,
                            borderColor: accentLavender,
                            textColor: foregroundText,
                            iconColor: foregroundText,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ServoTestScreen(
                                      robotConnection: robotConnection),
                                ),
                              );
                            },
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.68),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                  color: primaryCharcoal.withOpacity(0.12)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        primaryCharcoal,
                                        accentSage,
                                        accentLavender
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text("AI",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15)),
                                ),
                                const SizedBox(width: 10),
                                Text("Aprendizaje Inclusivo",
                                    style: TextStyle(
                                        color: foregroundText,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _blurCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
        child: Container(),
      ),
    );
  }

  Widget _mainButton({
    required BuildContext context,
    required IconData icon,
    required String text,
    required List<Color> gradient,
    required VoidCallback onPressed,
    bool outlined = false,
    Color? borderColor,
    Color? textColor,
    Color? iconColor,
  }) {
    if (!outlined) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'GeistSans',
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 1.1,
              ),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: gradient.first,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 6,
            shadowColor: gradient.first.withOpacity(0.18),
          ),
          onPressed: onPressed,
        ),
      );
    } else {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: Icon(icon, color: iconColor ?? gradient.first, size: 24),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'GeistSans',
                color: textColor ?? gradient.first,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 1.1,
              ),
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.44),
            side: BorderSide(color: borderColor ?? gradient.first, width: 2),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
          ),
          onPressed: onPressed,
        ),
      );
    }
  }
}
