import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/screens/work_order_detail_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class TechnicianHistoryScreen extends StatefulWidget {
  const TechnicianHistoryScreen({super.key});

  @override
  State<TechnicianHistoryScreen> createState() => _TechnicianHistoryScreenState();
}

class _TechnicianHistoryScreenState extends State<TechnicianHistoryScreen> {
  final _searchCtrl = TextEditingController();
  String _type = 'all';
  bool _isLoading = true;
  List<WorkOrderModel> _orders = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final res = await TechnicianApiService().fetchHistory(type: _type, search: _searchCtrl.text);
    if (!mounted) return;
    setState(() {
      _orders = res['success'] == true ? ((res['orders'] as List<WorkOrderModel>?) ?? []) : [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Tugas Selesai')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) => _load(),
                    decoration: InputDecoration(
                      hintText: 'Cari nama pelanggan / nomor SPK...',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Semua')),
                    DropdownMenuItem(value: 'installation', child: Text('PSB')),
                    DropdownMenuItem(value: 'repair', child: Text('Perbaikan')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _type = v);
                      _load();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _orders.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: const [Center(child: Text('Belum ada riwayat tugas selesai.'))],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _orders.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final o = _orders[index];
                            return Card(
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => WorkOrderDetailScreen(workOrderId: o.id)),
                                  );
                                },
                                title: Text(
                                  o.title,
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                                subtitle: Text(
                                  '${o.orderNumber} • ${o.customer?.name ?? '-'}\nOPM: ${o.opticalPowerDbm ?? '-'} dBm',
                                ),
                                isThreeLine: true,
                                trailing: const Icon(Icons.check_circle_rounded, color: TechColors.success),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

