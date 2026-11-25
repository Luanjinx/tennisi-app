import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/screens/history_screen.dart';
import 'package:isp_technician_app/screens/psb_form_screen.dart';
import 'package:isp_technician_app/screens/work_order_detail_screen.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class TechnicianDashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const TechnicianDashboardScreen({super.key, this.onNavigateTab});

  @override
  State<TechnicianDashboardScreen> createState() => _TechnicianDashboardScreenState();
}

class _TechnicianDashboardScreenState extends State<TechnicianDashboardScreen> {
  bool _isLoading = true;
  String? _error;
  DashboardMetrics? _metrics;
  List<WorkOrderModel> _orders = [];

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

    final res = await TechnicianApiService().fetchDashboard();
    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        _metrics = res['metrics'] as DashboardMetrics;
        _orders = (res['orders'] as List<WorkOrderModel>?) ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString() ?? 'Gagal memuat dashboard teknisi.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = TechnicianApiService().currentUser;

    return Scaffold(
      backgroundColor: TechColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        color: TechColors.primaryAccent,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  MediaQuery.paddingOf(context).top + 16,
                  16,
                  22,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [TechColors.primaryDark, TechColors.primaryAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          child: const Icon(Icons.engineering_rounded, color: TechColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, ${user?.name ?? 'Teknisi'}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Siap bertugas di lapangan hari ini',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const TechnicianHistoryScreen()),
                            );
                          },
                          icon: const Icon(Icons.history_rounded, color: Colors.white),
                          tooltip: 'Riwayat Tugas',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _metricCard('SPK Aktif', '${_metrics?.activeCount ?? 0}', Icons.assignment_rounded),
                        const SizedBox(width: 10),
                        _metricCard('Pasang Baru', '${_metrics?.psbCount ?? 0}', Icons.add_home_work_rounded),
                        const SizedBox(width: 10),
                        _metricCard('Selesai Hari Ini', '${_metrics?.completedToday ?? 0}', Icons.task_alt_rounded),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aksi Cepat Lapangan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: TechColors.textHeadline,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _quickActionTile(
                            icon: Icons.person_add_alt_1_rounded,
                            color: TechColors.primaryAccent,
                            title: 'Pasang Baru (PSB)',
                            subtitle: 'Input & aktivasi ONT',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const PsbFormScreen()),
                              ).then((created) {
                                if (created == true) _load();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _quickActionTile(
                            icon: Icons.support_agent_rounded,
                            color: TechColors.secondary,
                            title: 'Pool Tiket (${_metrics?.poolTicketCount ?? 0})',
                            subtitle: 'Klaim gangguan open',
                            onTap: () => widget.onNavigateTab?.call(1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _quickActionTile(
                      icon: Icons.verified_user_rounded,
                      color: TechColors.warning,
                      title: 'Persetujuan Daftar & Upgrade (${_metrics?.pendingPackageRequests ?? 0})',
                      subtitle: 'Review dan ACC pengajuan paket pelanggan',
                      onTap: () => widget.onNavigateTab?.call(2),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Daftar Tugas / SPK Aktif',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: TechColors.textHeadline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                ),
              )
            else if (_orders.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: TechColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: TechColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded, size: 42, color: TechColors.success),
                        const SizedBox(height: 10),
                        Text(
                          'Semua tugas aktif sudah selesai!',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: TechColors.textHeadline,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cek tab Pool Tiket untuk mengambil tiket gangguan baru.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: TechColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.separated(
                  itemCount: _orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _buildOrderCard(_orders[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: TechColors.primary, size: 18),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: TechColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: TechColors.border),
          boxShadow: TechColors.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: TechColors.textHeadline,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: TechColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(WorkOrderModel order) {
    final statusColor = order.isInProgress ? TechColors.secondary : TechColors.warning;
    final statusLabel = order.isInProgress ? 'Dikerjakan' : 'Menunggu';
    final typeLabel = order.isInstallation ? 'PSB / Instalasi' : 'Perbaikan';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WorkOrderDetailScreen(workOrderId: order.id)),
        ).then((_) => _load());
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: TechColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: TechColors.border),
          boxShadow: TechColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${order.orderNumber} • $typeLabel',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: TechColors.textMuted,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, color: TechColors.textMuted),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: TechColors.textHeadline,
              ),
            ),
            if (order.customer != null) ...[
              const SizedBox(height: 6),
              Text(
                '${order.customer!.name} (${order.customer!.customerNumber}) • ${order.customer!.packageName ?? '-'}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: TechColors.textBody,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                order.customer!.address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: TechColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

