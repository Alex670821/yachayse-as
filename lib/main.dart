import 'package:flutter/material.dart';
import 'package:yachaysenas/presentation/home/screens/HomeScreen.dart';
import 'package:yachaysenas/presentation/home/screens/settings_screen.dart';
import 'package:yachaysenas/presentation/home/screens/MainConnectedScreen.dart';
import 'package:yachaysenas/presentation/home/screens/sign_language_screen.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QhichwaSign',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/settings': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return SettingsScreen(
            robotConnection: args is RobotConnectionService ? args : null,
          );
        },
        '/main_connected': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return MainConnectedScreen(
            robotConnection: args is RobotConnectionService ? args : null,
          );
        },
        '/sign_language': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map<String, dynamic>) {
            return SignLanguageScreen(
              robotConnection:
                  args['robotConnection'] as RobotConnectionService?,
              startInWritingMode: args['startInWritingMode'] as bool? ?? false,
            );
          }
          return SignLanguageScreen(
            robotConnection: null,
            startInWritingMode: false,
          );
        },
      },
    );
  }
}
