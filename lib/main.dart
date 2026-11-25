import 'package:flutter/material.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/screens/login_screen.dart';
import 'package:isp_technician_app/screens/main_nav_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TechnicianApiService().init();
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
      home: ValueListenableBuilder<bool>(
        valueListenable: TechnicianApiService().authState,
        builder: (context, isAuth, _) {
          return isAuth ? const TechnicianMainScreen() : const TechnicianLoginScreen();
        },
      ),
    );
  }
}
