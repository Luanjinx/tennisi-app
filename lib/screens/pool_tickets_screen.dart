import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/screens/work_order_detail_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class PoolTicketsScreen extends StatefulWidget {
  const PoolTicketsScreen({super.key});

  @override
  State<PoolTicketsScreen> createState() => _PoolTicketsScreenState();
}

class _PoolTicketsScreenState extends State<PoolTicketsScreen> {
  bool _isLoading = true;
  bool _isClaiming = false;
  String? _error;
  List<PoolTicketModel> _tickets = [];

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
    final res = await TechnicianApiService().fetchPoolTickets();
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _tickets = (res['tickets'] as List<PoolTicketModel>?) ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString() ?? 'Gagal memuat pool tiket.';
        _isLoading = false;
      });
    }
  }

  Future<void> _claim(PoolTicketModel ticket) async {
    setState(() => _isClaiming = true);
    final res = await TechnicianApiService().claimTicket(ticket.id);
    if (!mounted) return;
    setState(() => _isClaiming = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? 'Tiket diklaim.'),
        backgroundColor: res['success'] == true ? TechColors.success : TechColors.danger,
      ),
    );

    if (res['success'] == true) {
      final woId = res['data']?['work_order_id'];
      if (woId is int) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WorkOrderDetailScreen(workOrderId: woId)),
        );
      }
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pool Tiket Gangguan')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(
                    children: [
                      Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)),
                    ],
                  )
                : _tickets.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: TechColors.border),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.inbox_rounded, size: 42, color: TechColors.textMuted),
                                const SizedBox(height: 10),
                                Text(
                                  'Belum ada tiket gangguan open di pool.',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _tickets.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final t = _tickets[index];
                          final prioColor = t.priority == 'high' ? TechColors.danger : TechColors.warning;
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(t.priority.toUpperCase()),
                                        backgroundColor: prioColor.withValues(alpha: 0.12),
                                        labelStyle: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: prioColor,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '#${t.ticketNumber}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: TechColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    t.subject,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (t.description.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      t.description,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12.5, color: TechColors.textBody),
                                    ),
                                  ],
                                  if (t.customer != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      '${t.customer!.name} • ${t.customer!.odpName ?? '-'} • ${t.customer!.address}',
                                      style: const TextStyle(fontSize: 12, color: TechColors.textMuted),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _isClaiming ? null : () => _claim(t),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: TechColors.primaryAccent,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.pan_tool_alt_rounded, size: 18),
                                      label: const Text('Ambil & Kerjakan Tiket Ini'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}

