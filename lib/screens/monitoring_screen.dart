import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/screens/psb_form_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class TechnicianMonitoringScreen extends StatefulWidget {
  const TechnicianMonitoringScreen({super.key});

  @override
  State<TechnicianMonitoringScreen> createState() => _TechnicianMonitoringScreenState();
}

class _TechnicianMonitoringScreenState extends State<TechnicianMonitoringScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res = await TechnicianApiService().fetchMonitoring();
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      setState(() {
        _data = Map<String, dynamic>.from(res['data']);
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString() ?? 'Gagal memuat data monitoring.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = _data?['router'] is Map ? Map<String, dynamic>.from(_data!['router']) : null;
    final routerStats = _data?['router_stats'] is Map ? Map<String, dynamic>.from(_data!['router_stats']) : null;
    final odpSummary = _data?['odp_summary'] is Map ? Map<String, dynamic>.from(_data!['odp_summary']) : {};
    final custStats = _data?['customer_stats'] is Map ? Map<String, dynamic>.from(_data!['customer_stats']) : {};
    final odps = (_data?['odps'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring & PSB'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PsbFormScreen()),
              ).then((created) {
                if (created == true) _load();
              });
            },
            icon: const Icon(Icons.person_add_alt_1_rounded),
            tooltip: 'Pasang Baru (PSB)',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text(_error!))])
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Router Core: ${router?['name'] ?? 'Belum ada router aktif'}',
                                style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text('Host: ${router?['host'] ?? '-'} • Status: ${router?['status'] ?? '-'}'),
                              if (routerStats != null && routerStats['success'] == true) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'CPU Load: ${routerStats['cpu_load'] ?? routerStats['cpu'] ?? '-'}% • Uptime: ${routerStats['uptime'] ?? '-'}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: TechColors.primaryAccent),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statBox('Aktif', '${custStats['active'] ?? 0}', TechColors.success),
                          const SizedBox(width: 8),
                          _statBox('Isolir', '${custStats['isolated'] ?? 0}', TechColors.danger),
                          const SizedBox(width: 8),
                          _statBox('Pending', '${custStats['pending'] ?? 0}', TechColors.warning),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kapasitas ODP (${odpSummary['total_used'] ?? 0}/${odpSummary['total_capacity'] ?? 0} port • ${odpSummary['utilization_percent'] ?? 0}%)',
                                style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 10),
                              ...odps.map((raw) {
                                final o = Map<String, dynamic>.from(raw);
                                final used = (o['used_ports'] as num?)?.toInt() ?? 0;
                                final total = (o['total_ports'] as num?)?.toInt() ?? 8;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(o['name']?.toString() ?? '-', style: const TextStyle(fontWeight: FontWeight.w700)),
                                          Text('$used / $total port', style: const TextStyle(fontSize: 12, color: TechColors.textMuted)),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      LinearProgressIndicator(
                                        value: total > 0 ? (used / total).clamp(0.0, 1.0) : 0.0,
                                        minHeight: 7,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _statBox(String label, String val, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Text(val, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 12, color: TechColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

