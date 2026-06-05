import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dashboard.dart';

void main() {
  runApp(const AgroSimApp());
}

class AgroSimApp extends StatelessWidget {
  const AgroSimApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroSim · Barrenador · Series de Potencias',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1F10),
        primaryColor: const Color(0xFF38A850),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38A850),
          secondary: Color(0xFF5DE37A),
          surface: Color(0xFF162B1C),
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme),
      ),
      home: const Dashboard(),
      debugShowCheckedModeBanner: false,
    );
  }
}
