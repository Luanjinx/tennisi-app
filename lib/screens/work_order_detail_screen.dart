import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class WorkOrderDetailScreen extends StatefulWidget {
  final int workOrderId;

  const WorkOrderDetailScreen({super.key, required this.workOrderId});

  @override
  State<WorkOrderDetailScreen> createState() => _WorkOrderDetailScreenState();
}

class _WorkOrderDetailScreenState extends State<WorkOrderDetailScreen> {
  final _opmController = TextEditingController();
  final _notesController = TextEditingController();
  final _replyController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;
  WorkOrderModel? _order;
  Map<String, dynamic>? _liveStatus;
  Map<String, dynamic>? _ontData;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _opmController.dispose();
    _notesController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final res = await TechnicianApiService().fetchWorkOrderDetail(widget.workOrderId);
    if (!mounted) return;

    if (res['success'] == true) {
      final wo = res['work_order'] as WorkOrderModel;
      _opmController.text = wo.opticalPowerDbm ?? wo.customer?.opticalPowerDbm ?? '';
      setState(() {
        _order = wo;
        _ontData = res['ont_data'] is Map ? Map<String, dynamic>.from(res['ont_data']) : null;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString() ?? 'Gagal memuat detail tugas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _startTask() async {
    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().startWorkOrder(widget.workOrderId);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _showSnack(res['message']?.toString() ?? 'Status diperbarui', res['success'] == true);
    if (res['success'] == true) _load();
  }

  Future<void> _completeTask() async {
    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().completeWorkOrder(
      widget.workOrderId,
      opticalPowerDbm: _opmController.text.trim().isEmpty ? null : _opmController.text.trim(),
      completionNotes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _showSnack(res['message']?.toString() ?? 'Tugas selesai', res['success'] == true);
    if (res['success'] == true) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _checkLiveConnection() async {
    final custId = _order?.customer?.id;
    if (custId == null) return;
    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().checkLiveStatus(custId);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (res['success'] == true && res['data'] is Map) {
        _liveStatus = Map<String, dynamic>.from(res['data']);
      }
    });
    if (res['success'] != true) {
      _showSnack(res['message']?.toString() ?? 'Gagal memeriksa koneksi.', false);
    }
  }

  Future<void> _showWifiDialog() async {
    final cust = _order?.customer;
    if (cust == null) return;

    final ssidCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool rebootAfter = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Ubah Wi-Fi ONT (TR-069)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ssidCtrl,
                decoration: const InputDecoration(labelText: 'Nama Wi-Fi (SSID)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: 'Password Baru (min 8 karakter, opsional)'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reboot ONT setelah simpan', style: TextStyle(fontSize: 13)),
                value: rebootAfter,
                onChanged: (v) => setDlgState(() => rebootAfter = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Kirim')),
          ],
        ),
      ),
    );

    if (confirmed == true && ssidCtrl.text.trim().isNotEmpty) {
      setState(() => _isSubmitting = true);
      final res = await TechnicianApiService().updateOntWifi(
        customerId: cust.id,
        ssid: ssidCtrl.text.trim(),
        password: passCtrl.text.trim(),
        reboot: rebootAfter,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnack(res['message']?.toString() ?? 'Selesai', res['success'] == true);
    }

    ssidCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _rebootOnt() async {
    final cust = _order?.customer;
    if (cust == null) return;
    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().rebootOnt(cust.id);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _showSnack(res['message']?.toString() ?? 'Perintah reboot dikirim', res['success'] == true);
  }

  Future<void> _sendTicketReply() async {
    final ticketId = _order?.ticket?.id;
    final msg = _replyController.text.trim();
    if (ticketId == null || msg.isEmpty) return;

    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().replyTicket(ticketId, msg);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (res['success'] == true) {
      _replyController.clear();
      _load();
    }
    _showSnack(res['message']?.toString() ?? 'Balasan dikirim', res['success'] == true);
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openWhatsApp(String phone) async {
    var clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.startsWith('0')) clean = '62${clean.substring(1)}';
    final uri = Uri.parse('https://wa.me/$clean');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showSnack(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? TechColors.success : TechColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_order?.orderNumber ?? 'Detail Tugas')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeaderCard(),
                      const SizedBox(height: 14),
                      if (_order?.customer != null) ...[
                        _buildCustomerCard(_order!.customer!),
                        const SizedBox(height: 14),
                        _buildLiveDiagnosticsCard(_order!.customer!),
                        const SizedBox(height: 14),
                      ],
                      if (_order?.ticket != null) ...[
                        _buildTicketThreadCard(_order!.ticket!),
                        const SizedBox(height: 14),
                      ],
                      if (!_order!.isCompleted) _buildActionCard(),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard() {
    final order = _order!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(order.status.toUpperCase()),
                  backgroundColor: TechColors.primaryAccent.withValues(alpha: 0.12),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    color: TechColors.primaryAccent,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  order.isInstallation ? 'Pasang Baru (PSB)' : 'Perbaikan',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: TechColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: TechColors.textHeadline,
              ),
            ),
            if (order.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                order.description,
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: TechColors.textBody),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard(WorkOrderCustomer cust) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Pelanggan & Lokasi',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            _infoRow('Nama', '${cust.name} (${cust.customerNumber})'),
            _infoRow('Paket', cust.packageName ?? '-'),
            _infoRow('PPPoE', cust.pppoeUsername ?? '-'),
            _infoRow('ODP / Port', '${cust.odpName ?? '-'} / Port ${cust.odpPort ?? '-'}'),
            _infoRow('Alamat', cust.address),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (cust.phone.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => _openWhatsApp(cust.phone),
                    icon: const Icon(Icons.chat_rounded, size: 17),
                    label: const Text('Chat WhatsApp'),
                  ),
                if (cust.latitude != null && cust.longitude != null)
                  OutlinedButton.icon(
                    onPressed: () => _openMaps(cust.latitude!, cust.longitude!),
                    icon: const Icon(Icons.map_rounded, size: 17),
                    label: const Text('Buka Google Maps'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveDiagnosticsCard(WorkOrderCustomer cust) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Koneksi & Kontrol ONT',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _checkLiveConnection,
                  icon: const Icon(Icons.network_check_rounded, size: 18),
                  label: const Text('Cek PPPoE Live'),
                ),
                if (cust.hasGenieacs) ...[
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _showWifiDialog,
                    icon: const Icon(Icons.wifi_rounded, size: 18),
                    label: const Text('Ubah Wi-Fi ONT'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _rebootOnt,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Reboot ONT'),
                  ),
                ],
              ],
            ),
            if (_liveStatus != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_liveStatus!['online'] == true ? TechColors.success : TechColors.warning)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _liveStatus!['online'] == true ? 'ONLINE' : 'OFFLINE',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                    Text('IP: ${_liveStatus!['ip'] ?? '-'} • Uptime: ${_liveStatus!['uptime'] ?? '-'}'),
                    Text('${_liveStatus!['message'] ?? ''}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
            if (_ontData != null && _ontData!['success'] == true) ...[
              const SizedBox(height: 10),
              Text(
                'GenieACS Rx Power: ${_ontData!['rx_power'] ?? '-'} dBm • SSID: ${_ontData!['ssid'] ?? '-'}',
                style: GoogleFonts.plusJakartaSans(fontSize: 12, color: TechColors.textBody),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTicketThreadCard(WorkOrderTicketInfo ticket) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tiket Terkait #${ticket.ticketNumber}',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...ticket.replies.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: r.senderType == 'technician'
                        ? TechColors.primaryAccent.withValues(alpha: 0.08)
                        : TechColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.senderName} (${r.senderType})',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(r.message, style: const TextStyle(fontSize: 12.5)),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: const InputDecoration(
                      hintText: 'Tulis balasan ke pelanggan...',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _isSubmitting ? null : _sendTicketReply,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard() {
    final order = _order!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Penyelesaian Tugas Lapangan',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (order.isPending) ...[
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _startTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TechColors.secondary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Mulai Dikerjakan'),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _opmController,
              decoration: const InputDecoration(
                labelText: 'Redaman OPM (dBm)',
                hintText: 'Contoh: -18.5',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan Penyelesaian',
                hintText: 'Keterangan hasil pengerjaan / instalasi...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _completeTask,
              style: ElevatedButton.styleFrom(
                backgroundColor: TechColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text('Selesaikan Tugas (Complete)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: TechColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

