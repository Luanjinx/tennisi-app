import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/services/technician_notification_service.dart';

class TechnicianApiService {
  static final TechnicianApiService _instance = TechnicianApiService._internal();
  factory TechnicianApiService() => _instance;
  TechnicianApiService._internal();

  static const String _tokenKey = 'technician_auth_token';
  static const String _userKey = 'technician_user_data';
  static const String _baseUrlKey = 'technician_base_url';
  static const String _oneSignalAppIdKey = 'technician_onesignal_app_id';

  String? _authToken;
  TechnicianUser? _currentUser;
  String? _lastSyncedOneSignalId;

  final ValueNotifier<bool> authState = ValueNotifier<bool>(false);

  bool get isAuthenticated => _authToken != null && _authToken!.isNotEmpty;
  TechnicianUser? get currentUser => _currentUser;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBaseUrl = prefs.getString(_baseUrlKey)?.trim();
    if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
      TechConfig.baseUrl = savedBaseUrl;
    }

    final cachedOneSignalAppId = prefs.getString(_oneSignalAppIdKey)?.trim() ?? '';
    if (cachedOneSignalAppId.isNotEmpty) {
      TechConfig.oneSignalAppId = cachedOneSignalAppId;
    }

    _authToken = prefs.getString(_tokenKey);
    final rawUser = prefs.getString(_userKey);
    if (rawUser != null) {
      try {
        _currentUser = TechnicianUser.fromJson(Map<String, dynamic>.from(jsonDecode(rawUser)));
      } catch (_) {}
    }

    TechnicianNotificationService().setSubscriptionObserver((subscriptionId) {
      syncOneSignalDevice(subscriptionId).ignore();
    });

    authState.value = isAuthenticated;

    if (TechConfig.oneSignalAppId.isNotEmpty) {
      await TechnicianNotificationService().init(appId: TechConfig.oneSignalAppId);
      if (isAuthenticated) {
        await syncOneSignalDevice();
      }
    }
  }

  Future<void> syncOneSignalDevice([String? subscriptionIdOverride]) async {
    if (!isAuthenticated) return;

    final user = _currentUser;
    if (user != null) {
      await TechnicianNotificationService().setStaffExternalId(
        user.id,
        role: user.role,
      );
    }

    final subId = (subscriptionIdOverride ?? TechnicianNotificationService().currentSubscriptionId)?.trim() ?? '';
    if (subId.isEmpty || subId == _lastSyncedOneSignalId) return;

    try {
      final response = await http
          .post(
            Uri.parse(TechConfig.oneSignalIdUrl),
            headers: TechConfig.getHeaders(token: _authToken),
            body: jsonEncode({'onesignal_id': subId}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        _lastSyncedOneSignalId = subId;
      }
    } catch (_) {}
  }

  Future<void> applyAppConfig(Map<String, dynamic>? appConfig) async {
    if (appConfig == null) return;
    final remoteId = appConfig['onesignal_app_id']?.toString().trim() ?? '';
    if (remoteId.isEmpty) return;

    TechConfig.oneSignalAppId = remoteId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_oneSignalAppIdKey, remoteId);

    TechnicianNotificationService().setSubscriptionObserver((subscriptionId) {
      syncOneSignalDevice(subscriptionId).ignore();
    });
    await TechnicianNotificationService().init(appId: remoteId);
    if (isAuthenticated) {
      await syncOneSignalDevice();
    }
  }

  Future<void> fetchAndSyncAppConfig() async {
    try {
      final response = await http
          .get(
            Uri.parse(TechConfig.publicAppConfigUrl),
            headers: TechConfig.getHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['data'] is Map) {
          await applyAppConfig(Map<String, dynamic>.from(decoded['data']));
        }
      }
    } catch (_) {}
  }

  Future<void> setBaseUrl(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.isEmpty) return;
    TechConfig.baseUrl = clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, clean);
  }

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse(TechConfig.loginUrl),
            headers: TechConfig.getHeaders(),
            body: jsonEncode({
              'login': identifier.trim(),
              'password': password,
            }),
          )
          .timeout(TechConfig.timeoutDuration);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final payload = data['data'] is Map ? Map<String, dynamic>.from(data['data']) : <String, dynamic>{};
        final userMap = payload['user'] is Map ? Map<String, dynamic>.from(payload['user']) : <String, dynamic>{};
        final role = userMap['role']?.toString().toLowerCase() ?? '';

        if (role != 'technician' && role != 'admin') {
          return {
            'success': false,
            'message': 'Akun ini bukan akun Teknisi/Admin (role: ${role.isEmpty ? 'customer' : role}).',
          };
        }

        final token = payload['token']?.toString() ?? data['token']?.toString();
        if (token == null || token.isEmpty) {
          return {'success': false, 'message': 'Token login tidak ditemukan.'};
        }

        _authToken = token;
        _currentUser = TechnicianUser.fromJson(userMap);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userKey, jsonEncode(userMap));
        authState.value = true;

        final appConfig = payload['app_config'] ?? data['app_config'];
        if (appConfig is Map) {
          applyAppConfig(Map<String, dynamic>.from(appConfig)).ignore();
        } else {
          fetchAndSyncAppConfig().ignore();
        }
        syncOneSignalDevice().ignore();

        return {'success': true, 'message': 'Login berhasil'};
      }

      return {
        'success': false,
        'message': data['message']?.toString() ?? 'Login gagal. Periksa email/HP dan password.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server: $e',
      };
    }
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await http
            .post(
              Uri.parse(TechConfig.logoutUrl),
              headers: TechConfig.getHeaders(token: _authToken),
            )
            .timeout(const Duration(seconds: 6));
      }
    } catch (_) {}

    _authToken = null;
    _currentUser = null;
    _lastSyncedOneSignalId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    authState.value = false;
    TechnicianNotificationService().clearStaffExternalId().ignore();
  }

  Future<Map<String, dynamic>> fetchDashboard() async {
    final res = await _getJson(TechConfig.dashboardUrl);
    if (res['success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data']);
      if (data['technician'] is Map) {
        _currentUser = TechnicianUser.fromJson(Map<String, dynamic>.from(data['technician']));
      }
      final metrics = DashboardMetrics.fromJson(
        data['metrics'] is Map ? Map<String, dynamic>.from(data['metrics']) : {},
      );
      final rawOrders = (data['active_orders'] as List?) ?? [];
      final orders = rawOrders.map((e) => WorkOrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
      return {'success': true, 'metrics': metrics, 'orders': orders};
    }
    return res;
  }

  Future<Map<String, dynamic>> fetchWorkOrderDetail(int id) async {
    final res = await _getJson(TechConfig.workOrderDetailUrl(id));
    if (res['success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data']);
      return {
        'success': true,
        'work_order': WorkOrderModel.fromJson(Map<String, dynamic>.from(data['work_order'])),
        'ont_data': data['ont_data'],
      };
    }
    return res;
  }

  Future<Map<String, dynamic>> startWorkOrder(int id) {
    return _postJson(TechConfig.workOrderStartUrl(id), {});
  }

  Future<Map<String, dynamic>> completeWorkOrder(
    int id, {
    String? opticalPowerDbm,
    String? completionNotes,
  }) {
    return _postJson(TechConfig.workOrderCompleteUrl(id), {
      'optical_power_dbm': opticalPowerDbm,
      'completion_notes': completionNotes,
    });
  }

  Future<Map<String, dynamic>> checkLiveStatus(int customerId) {
    return _getJson(TechConfig.liveStatusUrl(customerId));
  }

  Future<Map<String, dynamic>> updateOntWifi({
    required int customerId,
    required String ssid,
    String? password,
    bool reboot = false,
  }) {
    return _postJson(TechConfig.ontWifiUrl, {
      'customer_id': customerId,
      'ssid': ssid,
      if (password != null && password.isNotEmpty) 'password': password,
      'reboot': reboot,
    });
  }

  Future<Map<String, dynamic>> rebootOnt(int customerId) {
    return _postJson(TechConfig.ontRebootUrl, {'customer_id': customerId});
  }

  Future<Map<String, dynamic>> fetchPoolTickets() async {
    final res = await _getJson(TechConfig.poolTicketsUrl);
    if (res['success'] == true) {
      final list = (res['data'] as List?) ?? [];
      return {
        'success': true,
        'tickets': list.map((e) => PoolTicketModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      };
    }
    return res;
  }

  Future<Map<String, dynamic>> claimTicket(int ticketId) {
    return _postJson(TechConfig.claimTicketUrl(ticketId), {});
  }

  Future<Map<String, dynamic>> replyTicket(int ticketId, String message, {bool isInternal = false}) {
    return _postJson(TechConfig.replyTicketUrl(ticketId), {
      'message': message,
      'is_internal': isInternal,
    });
  }

  Future<Map<String, dynamic>> fetchPackageRequests({String? status}) async {
    final uri = Uri.parse(TechConfig.packageRequestsUrl).replace(
      queryParameters: (status != null && status.isNotEmpty && status != 'all') ? {'status': status} : null,
    );
    final res = await _getJson(uri.toString());
    if (res['success'] == true) {
      final dataObj = res['data'];
      final rawList = dataObj is Map ? ((dataObj['data'] as List?) ?? []) : ((dataObj as List?) ?? []);
      return {
        'success': true,
        'requests': rawList.map((e) => TechPackageRequestModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      };
    }
    return res;
  }

  Future<Map<String, dynamic>> approvePackageRequest(int id, {String? notes}) {
    return _postJson(TechConfig.approvePackageRequestUrl(id), {
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
  }

  Future<Map<String, dynamic>> rejectPackageRequest(int id, String reason) {
    return _postJson(TechConfig.rejectPackageRequestUrl(id), {
      'reason': reason,
    });
  }

  Future<Map<String, dynamic>> fetchHistory({String? type, String? search}) async {
    final params = <String, String>{};
    if (type != null && type.isNotEmpty && type != 'all') params['type'] = type;
    if (search != null && search.trim().isNotEmpty) params['search'] = search.trim();
    final uri = Uri.parse(TechConfig.historyUrl).replace(queryParameters: params.isNotEmpty ? params : null);
    final res = await _getJson(uri.toString());
    if (res['success'] == true) {
      final list = (res['data'] as List?) ?? [];
      return {
        'success': true,
        'orders': list.map((e) => WorkOrderModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      };
    }
    return res;
  }

  Future<Map<String, dynamic>> fetchMonitoring() {
    return _getJson(TechConfig.monitoringUrl);
  }

  Future<Map<String, dynamic>> fetchPsbOptions() {
    return _getJson(TechConfig.psbOptionsUrl);
  }

  Future<Map<String, dynamic>> fetchOdpPorts(int odpId) {
    return _getJson(TechConfig.odpPortsUrl(odpId));
  }

  Future<Map<String, dynamic>> submitPsb(Map<String, dynamic> payload) {
    return _postJson(TechConfig.psbStoreUrl, payload);
  }

  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return _postJson(TechConfig.updatePasswordUrl, {
      'current_password': currentPassword,
      'password': newPassword,
      'password_confirmation': confirmPassword,
    });
  }

  Future<Map<String, dynamic>> _getJson(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: TechConfig.getHeaders(token: _authToken))
          .timeout(TechConfig.timeoutDuration);

      return _decodeResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  Future<Map<String, dynamic>> _postJson(String url, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: TechConfig.getHeaders(token: _authToken),
            body: jsonEncode(body),
          )
          .timeout(TechConfig.timeoutDuration);

      return _decodeResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode == 401) {
      logout();
      return {'success': false, 'message': 'Sesi berakhir. Silakan login kembali.'};
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        if (!decoded.containsKey('success')) {
          decoded['success'] = response.statusCode >= 200 && response.statusCode < 300;
        }
        return decoded;
      }
      return {'success': false, 'message': 'Format respons tidak valid.'};
    } catch (_) {
      return {'success': false, 'message': 'HTTP ${response.statusCode}: Gagal memproses respons server.'};
    }
  }
}

