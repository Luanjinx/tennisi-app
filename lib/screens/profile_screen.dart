import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/screens/history_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';
import 'package:isp_technician_app/widgets/confirm_exit_dialog.dart';

class TechnicianProfileScreen extends StatefulWidget {
  const TechnicianProfileScreen({super.key});

  @override
  State<TechnicianProfileScreen> createState() => _TechnicianProfileScreenState();
}

class _TechnicianProfileScreenState extends State<TechnicianProfileScreen> {
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _serverCtrl = TextEditingController(text: TechConfig.baseUrl);
  bool _isSaving = false;

  @override
  void dispose() {
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    _serverCtrl.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    setState(() => _isSaving = true);
    final res = await TechnicianApiService().updatePassword(
      currentPassword: _oldPassCtrl.text,
      newPassword: _newPassCtrl.text,
      confirmPassword: _confirmPassCtrl.text,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? 'Selesai'),
        backgroundColor: res['success'] == true ? TechColors.success : TechColors.danger,
      ),
    );

    if (res['success'] == true) {
      _oldPassCtrl.clear();
      _newPassCtrl.clear();
      _confirmPassCtrl.clear();
    }
  }

  Future<void> _saveServerUrl() async {
    await TechnicianApiService().setBaseUrl(_serverCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('URL Server disimpan: ${TechConfig.baseUrl}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = TechnicianApiService().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Teknisi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: TechColors.primaryDark,
                child: Icon(Icons.engineering_rounded, color: TechColors.primary),
              ),
              title: Text(user?.name ?? 'Teknisi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
              subtitle: Text('${user?.email ?? ''}\nRole: ${user?.role ?? 'technician'}'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history_rounded, color: TechColors.primaryAccent),
              title: const Text('Riwayat Tugas Selesai'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TechnicianHistoryScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Ubah Password Akun', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _oldPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password Lama', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _newPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password Baru', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _confirmPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Konfirmasi Password Baru', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _updatePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TechColors.primaryAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Simpan Password Baru'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Server Backend URL', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _serverCtrl,
                    decoration: const InputDecoration(labelText: 'Base URL', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: _saveServerUrl, child: const Text('Simpan URL Server')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirmed = await showTechConfirmDialog(
                  context,
                  title: 'Konfirmasi Keluar',
                  message: 'Apakah Anda yakin ingin keluar dari akun teknisi di perangkat ini?',
                  confirmLabel: 'Keluar',
                  isDanger: true,
                );
                if (confirmed) {
                  await TechnicianApiService().logout();
                }
              },
              style: OutlinedButton.styleFrom(foregroundColor: TechColors.danger),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari Akun'),
            ),
          ),
        ],
      ),
    );
  }
}

