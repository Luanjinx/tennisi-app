import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

class PsbFormScreen extends StatefulWidget {
  const PsbFormScreen({super.key});

  @override
  State<PsbFormScreen> createState() => _PsbFormScreenState();
}

class _PsbFormScreenState extends State<PsbFormScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _pppoeUserCtrl = TextEditingController();
  final _pppoePassCtrl = TextEditingController();
  final _opmCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();

  bool _isLoadingOptions = true;
  bool _isSubmitting = false;

  List<Map<String, dynamic>> _routers = [];
  List<Map<String, dynamic>> _packages = [];
  List<Map<String, dynamic>> _odps = [];
  List<Map<String, dynamic>> _odpPorts = [];

  int? _selectedRouterId;
  int? _selectedPackageId;
  int? _selectedOdpId;
  int? _selectedOdpPort;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _pppoeUserCtrl.dispose();
    _pppoePassCtrl.dispose();
    _opmCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    final res = await TechnicianApiService().fetchPsbOptions();
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data']);
      final routers = ((data['routers'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      final packages = ((data['packages'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      final odps = ((data['odps'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      setState(() {
        _routers = routers;
        _packages = packages;
        _odps = odps;
        if (routers.isNotEmpty) _selectedRouterId = routers.first['id'] as int?;
        if (packages.isNotEmpty) _selectedPackageId = packages.first['id'] as int?;
        _isLoadingOptions = false;
      });
    } else {
      setState(() => _isLoadingOptions = false);
    }
  }

  Future<void> _loadPorts(int odpId) async {
    setState(() {
      _selectedOdpPort = null;
      _odpPorts = [];
    });
    final res = await TechnicianApiService().fetchOdpPorts(odpId);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final ports = ((res['data']['ports'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      setState(() => _odpPorts = ports);
    }
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty ||
        _pppoeUserCtrl.text.trim().isEmpty ||
        _pppoePassCtrl.text.trim().isEmpty ||
        _selectedRouterId == null ||
        _selectedPackageId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi seluruh field wajib terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await TechnicianApiService().submitPsb({
      'name': _nameCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      if (_emailCtrl.text.trim().isNotEmpty) 'email': _emailCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'router_id': _selectedRouterId,
      'package_id': _selectedPackageId,
      if (_selectedOdpId != null) 'odp_id': _selectedOdpId,
      if (_selectedOdpPort != null) 'odp_port': _selectedOdpPort,
      'pppoe_username': _pppoeUserCtrl.text.trim(),
      'pppoe_password': _pppoePassCtrl.text.trim(),
      if (_opmCtrl.text.trim().isNotEmpty) 'optical_power_dbm': _opmCtrl.text.trim(),
      if (double.tryParse(_latCtrl.text.trim()) != null) 'latitude': double.parse(_latCtrl.text.trim()),
      if (double.tryParse(_lngCtrl.text.trim()) != null) 'longitude': double.parse(_lngCtrl.text.trim()),
    });

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? 'Diproses'),
        backgroundColor: res['success'] == true ? TechColors.success : TechColors.danger,
      ),
    );

    if (res['success'] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pasang Baru (PSB) Lapangan')),
      body: _isLoadingOptions
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field(_nameCtrl, 'Nama Lengkap Pelanggan *'),
                _field(_phoneCtrl, 'No. WhatsApp / HP *', keyboardType: TextInputType.phone),
                _field(_emailCtrl, 'Email (Opsional)', keyboardType: TextInputType.emailAddress),
                _field(_addressCtrl, 'Alamat Pemasangan *', maxLines: 2),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: _selectedRouterId,
                  decoration: const InputDecoration(labelText: 'Router MikroTik *', border: OutlineInputBorder()),
                  items: _routers
                      .map((r) => DropdownMenuItem<int>(value: r['id'] as int, child: Text('${r['name']} (${r['host']})')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedRouterId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedPackageId,
                  decoration: const InputDecoration(labelText: 'Paket Internet *', border: OutlineInputBorder()),
                  items: _packages
                      .map((p) => DropdownMenuItem<int>(
                            value: p['id'] as int,
                            child: Text('${p['name']} (${TechConfig.rupiah(num.tryParse(p['price'].toString()))})'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedPackageId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedOdpId,
                  decoration: const InputDecoration(labelText: 'Pilih ODP (Opsional)', border: OutlineInputBorder()),
                  items: _odps
                      .map((o) => DropdownMenuItem<int>(
                            value: o['id'] as int,
                            child: Text('${o['name']} (${o['used_ports']}/${o['total_ports']})'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    setState(() => _selectedOdpId = v);
                    if (v != null) _loadPorts(v);
                  },
                ),
                if (_odpPorts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Pilih Port ODP:', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _odpPorts.map((p) {
                      final port = p['port'] as int;
                      final used = p['is_used'] == true;
                      return ChoiceChip(
                        label: Text('Port $port${used ? ' (Terisi)' : ''}'),
                        selected: _selectedOdpPort == port,
                        onSelected: used ? null : (_) => setState(() => _selectedOdpPort = port),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                _field(_pppoeUserCtrl, 'Username PPPoE *'),
                _field(_pppoePassCtrl, 'Password PPPoE *'),
                _field(_opmCtrl, 'Redaman OPM (dBm, Opsional)'),
                Row(
                  children: [
                    Expanded(child: _field(_latCtrl, 'Latitude', keyboardType: TextInputType.number)),
                    const SizedBox(width: 10),
                    Expanded(child: _field(_lngCtrl, 'Longitude', keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TechColors.primaryAccent,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(_isSubmitting ? 'Menyimpan...' : 'Aktifkan & Sync MikroTik'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, {int maxLines = 1, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }
}

