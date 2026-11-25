import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class TechPackageRequestsScreen extends StatefulWidget {
  const TechPackageRequestsScreen({super.key});

  @override
  State<TechPackageRequestsScreen> createState() => _TechPackageRequestsScreenState();
}

class _TechPackageRequestsScreenState extends State<TechPackageRequestsScreen> {
  String _statusFilter = 'pending';
  bool _isLoading = true;
  bool _isProcessing = false;
  String? _error;
  List<TechPackageRequestModel> _requests = [];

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
    final res = await TechnicianApiService().fetchPackageRequests(status: _statusFilter);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _requests = (res['requests'] as List<TechPackageRequestModel>?) ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString() ?? 'Gagal memuat pengajuan.';
        _isLoading = false;
      });
    }
  }

  Future<void> _approve(TechPackageRequestModel req) async {
    final notesCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('ACC ${req.requestNumber}?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${req.customerName} (${req.typeLabel}) -> ${req.requestedPackageName}'),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Catatan ACC (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: TechColors.primaryAccent, foregroundColor: Colors.white),
            child: const Text('Setujui (ACC)'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isProcessing = true);
      final res = await TechnicianApiService().approvePackageRequest(req.id, notes: notesCtrl.text.trim());
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showSnack(res['message']?.toString() ?? 'Diproses', res['success'] == true);
      if (res['success'] == true) _load();
    }
    notesCtrl.dispose();
  }

  Future<void> _reject(TechPackageRequestModel req) async {
    final reasonCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tolak ${req.requestNumber}?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Alasan Penolakan *',
            hintText: 'Contoh: Lokasi di luar jangkauan ODP',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: TechColors.danger, foregroundColor: Colors.white),
            child: const Text('Tolak Pengajuan'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final reason = reasonCtrl.text.trim();
      if (reason.isEmpty) {
        _showSnack('Alasan penolakan wajib diisi.', false);
      } else {
        setState(() => _isProcessing = true);
        final res = await TechnicianApiService().rejectPackageRequest(req.id, reason);
        if (!mounted) return;
        setState(() => _isProcessing = false);
        _showSnack(res['message']?.toString() ?? 'Ditolak', res['success'] == true);
        if (res['success'] == true) _load();
      }
    }
    reasonCtrl.dispose();
  }

  void _showSnack(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: ok ? TechColors.success : TechColors.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    const filters = [
      ('pending', 'Menunggu ACC'),
      ('approved', 'Disetujui'),
      ('rejected', 'Ditolak'),
      ('all', 'Semua'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Persetujuan Paket')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: filters.map((f) {
                final active = _statusFilter == f.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f.$2),
                    selected: active,
                    onSelected: (_) {
                      setState(() => _statusFilter = f.$1);
                      _load();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text(_error!))])
                      : _requests.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(24),
                              children: const [Center(child: Text('Tidak ada data pengajuan.'))],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _requests.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 12),
                              itemBuilder: (context, index) => _buildRequestCard(_requests[index]),
                            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(TechPackageRequestModel r) {
    final badgeColor = r.isApproved
        ? TechColors.success
        : (r.isRejected ? TechColors.danger : TechColors.warning);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(r.typeLabel),
                  backgroundColor: TechColors.secondary.withValues(alpha: 0.12),
                  labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: TechColors.secondary),
                ),
                const SizedBox(width: 6),
                Chip(
                  label: Text(r.status.toUpperCase()),
                  backgroundColor: badgeColor.withValues(alpha: 0.12),
                  labelStyle: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: badgeColor),
                ),
                const Spacer(),
                Text(r.requestNumber, style: const TextStyle(fontSize: 11.5, color: TechColors.textMuted)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${r.customerName} (${r.customerNumber})',
              style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Text(
              '${r.customerPhone} • ${r.customerAddress}',
              style: const TextStyle(fontSize: 12, color: TechColors.textMuted),
            ),
            const SizedBox(height: 8),
            Text(
              r.currentPackageName != null
                  ? '${r.currentPackageName} -> ${r.requestedPackageName} (${TechConfig.rupiah(r.requestedPackagePrice)})'
                  : 'Paket Dipilih: ${r.requestedPackageName} (${TechConfig.rupiah(r.requestedPackagePrice)})',
              style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: TechColors.primaryDark),
            ),
            if (r.customerNotes != null && r.customerNotes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Catatan Pelanggan: ${r.customerNotes}', style: const TextStyle(fontSize: 12)),
            ],
            if (r.isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : () => _reject(r),
                      style: OutlinedButton.styleFrom(foregroundColor: TechColors.danger),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : () => _approve(r),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TechColors.primaryAccent,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('ACC Pengajuan'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

