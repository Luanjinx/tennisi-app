import 'package:flutter/material.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NetSpeedTechnicianApp());
}

class NetSpeedTechnicianApp extends StatelessWidget {
  const NetSpeedTechnicianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetSpeed Teknisi',
      debugShowCheckedModeBanner: false,
      theme: TechTheme.lightTheme,
      home: const TechnicianSplashScreen(),
    );
  }
}
