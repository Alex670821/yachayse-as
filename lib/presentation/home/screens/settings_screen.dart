import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yachaysenas/presentation/home/screens/DictionaryScreen.dart';
import 'package:yachaysenas/presentation/home/screens/sign_language_screen.dart';
import 'package:yachaysenas/presentation/home/screens/ServoTestScreen.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'package:yachaysenas/infraestructure/localization/app_localizations.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';

// Paleta minimalista blanco, negro, gris
const Color backgroundColor = Color(0xFFF9F9F9); // blanco
const Color foregroundColor = Color(0xFF181818); // negro
const Color mutedTextColor = Color(0xFF616161); // gris
const Color accentLavender = Color(0xFFD6B4FC);
const Color accentPink = Color(0xFFF9A8D4);

class SettingsScreen extends StatefulWidget {
  final RobotConnectionService? robotConnection;
  const SettingsScreen({Key? key, this.robotConnection}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _scaled(
      BuildContext context, double desktop, double tablet, double mobile) {
    double w = MediaQuery.of(context).size.width;
    if (w < 500) return mobile;
    if (w < 1100) return tablet;
    return desktop;
  }

  @override
  Widget build(BuildContext context) {
    final availableWidth = MediaQuery.of(context).size.width;
    final availableHeight = MediaQuery.of(context).size.height;
    final bool isMobile = availableWidth < 500;
    final bool isTablet = availableWidth < 1100 && !isMobile;
    final double sidePadding = _scaled(context, 80, 40, 16);

    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: backgroundColor,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Container(
              width: availableWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        top: sidePadding,
                        left: sidePadding,
                        right: sidePadding),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_new,
                              color: foregroundColor,
                              size: _scaled(context, 26, 24, 21)),
                          tooltip: "Volver",
                          onPressed: () => Navigator.pop(context),
                        ),
                        Container(
                          width: _scaled(context, 36, 32, 26),
                          height: _scaled(context, 36, 32, 26),
                          decoration: BoxDecoration(
                            color: foregroundColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "AI",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: _scaled(context, 15, 13, 11),
                                fontFamily: 'GeistSans'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            "Aprendizaje Inclusivo",
                            style: TextStyle(
                                color: mutedTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: _scaled(context, 15, 13, 11),
                                fontFamily: 'GeistSans'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          icon: Icon(Icons.settings,
                              color: foregroundColor,
                              size: _scaled(context, 29, 26, 23)),
                          tooltip: "Configuración",
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: _scaled(context, 28, 16, 10)),
                    child: Text(
                      "DPMTQLSM-IA",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: _scaled(context, 44, 32, 22),
                        fontWeight: FontWeight.w900,
                        color: foregroundColor,
                        letterSpacing: 1.5,
                        fontFamily: 'GeistSans',
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: sidePadding,
                        vertical: _scaled(context, 19, 13, 8)),
                    child: _buildLanguageSelector(context, isMobile),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: sidePadding),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSettingsOption(
                            AppLocalizations.dictionary,
                            Icons.menu_book_rounded,
                            mutedTextColor,
                            _navigateToDictionary,
                            _scaled(context, 18, 16, 13)),
                        _buildSettingsOption(
                            AppLocalizations.write,
                            Icons.edit_note_rounded,
                            mutedTextColor,
                            _navigateToWrite,
                            _scaled(context, 18, 16, 13)),
                        _buildSettingsOption(
                            AppLocalizations.about,
                            Icons.info_rounded,
                            foregroundColor,
                            _showAboutDialog,
                            _scaled(context, 18, 16, 13)),
                        _buildSettingsOption(
                            AppLocalizations.servoTest,
                            Icons.settings_applications_rounded,
                            mutedTextColor,
                            _navigateToServoTest,
                            _scaled(context, 18, 16, 13)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                        bottom: _scaled(context, 24, 16, 8),
                        top: _scaled(context, 18, 12, 8)),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/images/logo_ucacue.svg',
                        height: _scaled(context, 40, 30, 18),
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
    );
  }

  Widget _buildSettingsOption(
    String title,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
    double fontSize,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: fontSize < 15 ? 4 : 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: mutedTextColor.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: iconColor.withOpacity(0.06),
              blurRadius: 6,
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(
            vertical: fontSize < 15 ? 9 : 13,
            horizontal: fontSize < 15 ? 12 : 17),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: fontSize + 6),
            const SizedBox(width: 11),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDictionary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DictionaryScreen(),
      ),
    );
  }

  void _navigateToServoTest() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServoTestScreen(
          robotConnection: widget.robotConnection,
        ),
      ),
    );
  }

  void _navigateToWrite() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => SignLanguageScreen(
          robotConnection: null,
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        double fontSize = _scaled(context, 16, 14, 12);
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            AppLocalizations.aboutTitle,
            style: TextStyle(
              fontFamily: 'GeistSans',
              fontSize: fontSize + 5,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.appName,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: foregroundColor,
                ),
              ),
              SizedBox(height: 8),
              Text(
                AppLocalizations.university,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize - 2,
                  color: mutedTextColor,
                ),
              ),
              SizedBox(height: 9),
              Text(
                AppLocalizations.version,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize - 4,
                  color: mutedTextColor.withOpacity(0.55),
                ),
              ),
              SizedBox(height: 12),
              Center(
                child: SvgPicture.asset(
                  'assets/images/logo_ucacue.svg',
                  height: fontSize + 14,
                  colorFilter:
                      const ColorFilter.mode(foregroundColor, BlendMode.srcIn),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                backgroundColor: foregroundColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                    horizontal: fontSize, vertical: fontSize - 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                AppLocalizations.close,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize - 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageSelector(BuildContext context, bool isMobile) {
    double fontSize = _scaled(context, 15, 14, 11);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: EdgeInsets.all(fontSize + 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: mutedTextColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: mutedTextColor.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.language,
                color: foregroundColor,
                size: fontSize + 5,
              ),
              SizedBox(width: 10),
              Text(
                AppLocalizations.language,
                style: TextStyle(
                  fontFamily: 'GeistSans',
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildLanguageOption(
                  AppLocalizations.spanish,
                  AppLanguage.spanish,
                  Icons.flag,
                  mutedTextColor,
                  fontSize,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _buildLanguageOption(
                  AppLocalizations.quechua,
                  AppLanguage.quechua,
                  Icons.flag_outlined,
                  foregroundColor,
                  fontSize,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String text, AppLanguage language, IconData icon,
      Color color, double fontSize) {
    final isSelected = AppLocalizations.currentLanguage == language;

    return GestureDetector(
      onTap: () {
        AppLocalizations.setLanguage(language);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.changeLanguage}: $text',
              style: TextStyle(
                fontFamily: 'GeistSans',
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            backgroundColor: foregroundColor,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            vertical: fontSize < 13 ? 7 : 10,
            horizontal: fontSize < 13 ? 9 : 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.19) : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected
                ? foregroundColor.withOpacity(0.5)
                : mutedTextColor.withOpacity(0.15),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? foregroundColor : color,
              size: fontSize + 2,
            ),
            SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                fontFamily: 'GeistSans',
                fontSize: fontSize - 1,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? foregroundColor : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
