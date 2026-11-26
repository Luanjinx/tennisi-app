import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';

bool _isTechExitDialogOpen = false;

Future<bool> showTechConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Keluar',
  bool isDanger = true,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: TechColors.textHeadline,
        ),
      ),
      content: Text(
        message,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          color: TechColors.textMuted,
          height: 1.4,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            'Batal',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: TechColors.textMuted,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDanger ? TechColors.danger : TechColors.primaryAccent,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(
            confirmLabel,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  return res == true;
}

Future<void> confirmTechAppExit(BuildContext context) async {
  if (_isTechExitDialogOpen || !context.mounted) return;
  _isTechExitDialogOpen = true;
  try {
    final confirmed = await showTechConfirmDialog(
      context,
      title: 'Konfirmasi Keluar',
      message: 'Apakah Anda yakin ingin keluar dari aplikasi NetSpeed Teknisi?',
      confirmLabel: 'Keluar',
      isDanger: true,
    );
    if (confirmed) {
      await SystemNavigator.pop();
    }
  } finally {
    _isTechExitDialogOpen = false;
  }
}

