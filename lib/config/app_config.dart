import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class TechColors {
  static const Color primary = Color(0xFF00E07E);
  static const Color primaryDark = Color(0xFF064E3B);
  static const Color primaryAccent = Color(0xFF047857);
  static const Color secondary = Color(0xFF0EA5E9);
  static const Color background = Color(0xFFF3F6F9);
  static const Color surface = Colors.white;
  static const Color surfaceAlt = Color(0xFFF8FAFC);
  static const Color textHeadline = Color(0xFF0F172A);
  static const Color textBody = Color(0xFF334155);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];
}

class TechTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: TechColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: TechColors.primaryAccent,
        primary: TechColors.primaryAccent,
        secondary: TechColors.secondary,
        surface: TechColors.surface,
      ),
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: TechColors.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: TechColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: TechColors.border),
        ),
      ),
    );
  }
}

class TechConfig {
  static String baseUrl = 'https://ryzprjkt.cloud';
  static String oneSignalAppId = '';
  static const String apiPrefix = '/api';
  static const Duration timeoutDuration = Duration(seconds: 15);

  static String get apiBaseUrl => '$baseUrl$apiPrefix';
  static String get publicAppConfigUrl => '$apiBaseUrl/public/app-config';
  static String get oneSignalIdUrl => '$apiBaseUrl/auth/onesignal-id';
  static String get loginUrl => '$apiBaseUrl/auth/login';
  static String get logoutUrl => '$apiBaseUrl/auth/logout';
  static String get dashboardUrl => '$apiBaseUrl/technician/dashboard';
  static String workOrderDetailUrl(int id) => '$apiBaseUrl/technician/work-orders/$id';
  static String workOrderStartUrl(int id) => '$apiBaseUrl/technician/work-orders/$id/start';
  static String workOrderCompleteUrl(int id) => '$apiBaseUrl/technician/work-orders/$id/complete';
  static String liveStatusUrl(int customerId) => '$apiBaseUrl/technician/customers/$customerId/live-status';
  static String get ontWifiUrl => '$apiBaseUrl/technician/ont/wifi';
  static String get ontRebootUrl => '$apiBaseUrl/technician/ont/reboot';
  static String get poolTicketsUrl => '$apiBaseUrl/technician/pool-tickets';
  static String claimTicketUrl(int id) => '$apiBaseUrl/technician/pool-tickets/$id/claim';
  static String replyTicketUrl(int id) => '$apiBaseUrl/technician/tickets/$id/reply';
  static String get packageRequestsUrl => '$apiBaseUrl/technician/package-requests';
  static String approvePackageRequestUrl(int id) => '$apiBaseUrl/technician/package-requests/$id/approve';
  static String rejectPackageRequestUrl(int id) => '$apiBaseUrl/technician/package-requests/$id/reject';
  static String get historyUrl => '$apiBaseUrl/technician/history';
  static String get monitoringUrl => '$apiBaseUrl/technician/monitoring';
  static String get psbOptionsUrl => '$apiBaseUrl/technician/psb/options';
  static String odpPortsUrl(int odpId) => '$apiBaseUrl/technician/odps/$odpId/ports';
  static String get psbStoreUrl => '$apiBaseUrl/technician/psb';
  static String get updatePasswordUrl => '$apiBaseUrl/technician/profile/password';

  static Map<String, String> getHeaders({String? token}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static String rupiah(num? amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount ?? 0);
  }
}

