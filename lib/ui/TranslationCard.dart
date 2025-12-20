import 'package:flutter/material.dart';

// Paleta moderna igual que el resto de la app
const Color primaryIndigo = Color(0xFF4B3FE4);
const Color secondaryTeal = Color(0xFF2EC4B6);
const Color accentLavender = Color(0xFFD6B4FC);
const Color chart4Pink = Color(0xFFF9A8D4);
const Color background = Color(0xFFF8F9FE);
const Color foreground = Color(0xFF212121);

class TranslationCard extends StatelessWidget {
  final String quechua;
  final String espanol;
  final bool darkMode;

  const TranslationCard({
    Key? key,
    required this.quechua,
    required this.espanol,
    this.darkMode = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final double fontSize = isLandscape ? 22 : 18;
    final double labelFontSize = isLandscape ? 18 : 15;
    final double verticalPadding = isLandscape ? 23 : 17;

    final content = isLandscape
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.language, color: primaryIndigo, size: 42),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (rect) => LinearGradient(
                        colors: [primaryIndigo, secondaryTeal, accentLavender],
                      ).createShader(rect),
                      child: Text("Quechua",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: labelFontSize,
                            fontFamily: 'GeistSans',
                            color: Colors.white,
                            letterSpacing: 1.25,
                          )),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4, bottom: 15),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 10),
                      decoration: BoxDecoration(
                        color: accentLavender.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: accentLavender.withOpacity(0.08),
                            blurRadius: 7,
                          ),
                        ],
                      ),
                      child: Text(
                        quechua.isNotEmpty ? quechua : "(Vacío)",
                        style: TextStyle(
                          fontSize: fontSize + 2,
                          fontFamily: 'GeistSans',
                          color: secondaryTeal,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ShaderMask(
                      shaderCallback: (rect) => LinearGradient(
                        colors: [primaryIndigo, chart4Pink],
                      ).createShader(rect),
                      child: Text("Español",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: labelFontSize,
                            fontFamily: 'GeistSans',
                            color: Colors.white,
                            letterSpacing: 1.25,
                          )),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 10),
                      decoration: BoxDecoration(
                        color: primaryIndigo.withOpacity(0.11),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: primaryIndigo.withOpacity(0.08),
                            blurRadius: 7,
                          ),
                        ],
                      ),
                      child: Text(
                        espanol.isNotEmpty ? espanol : "(Vacío)",
                        style: TextStyle(
                          fontSize: fontSize + 2,
                          fontFamily: 'GeistSans',
                          color: primaryIndigo,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.language, color: secondaryTeal, size: 34),
                  const SizedBox(width: 16),
                  ShaderMask(
                    shaderCallback: (rect) => LinearGradient(
                      colors: [primaryIndigo, secondaryTeal, accentLavender],
                    ).createShader(rect),
                    child: Text("Quechua",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: labelFontSize,
                          fontFamily: 'GeistSans',
                          color: Colors.white,
                          letterSpacing: 1.25,
                        )),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                margin: const EdgeInsets.only(left: 48, top: 4, bottom: 15),
                decoration: BoxDecoration(
                  color: accentLavender.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: accentLavender.withOpacity(0.08),
                      blurRadius: 7,
                    ),
                  ],
                ),
                child: Text(
                  quechua.isNotEmpty ? quechua : "(Vacío)",
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontFamily: 'GeistSans',
                    color: secondaryTeal,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.translate, color: chart4Pink, size: 27),
                  const SizedBox(width: 13),
                  ShaderMask(
                    shaderCallback: (rect) => LinearGradient(
                      colors: [primaryIndigo, chart4Pink],
                    ).createShader(rect),
                    child: Text("Español",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: labelFontSize,
                          fontFamily: 'GeistSans',
                          color: Colors.white,
                          letterSpacing: 1.25,
                        )),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                margin: const EdgeInsets.only(left: 48, top: 4),
                decoration: BoxDecoration(
                  color: primaryIndigo.withOpacity(0.11),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: primaryIndigo.withOpacity(0.08),
                      blurRadius: 7,
                    ),
                  ],
                ),
                child: Text(
                  espanol.isNotEmpty ? espanol : "(Vacío)",
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontFamily: 'GeistSans',
                    color: primaryIndigo,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      child: Card(
        color: background,
        elevation: 9,
        shadowColor: accentLavender.withOpacity(0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: 32.0, vertical: verticalPadding),
          child: SingleChildScrollView(
            scrollDirection: isLandscape ? Axis.horizontal : Axis.vertical,
            child: SizedBox(
              width: isLandscape ? size.width * 0.7 : null,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
