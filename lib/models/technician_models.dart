class TechnicianUser {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;

  TechnicianUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory TechnicianUser.fromJson(Map<String, dynamic> json) {
    return TechnicianUser(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? 'Teknisi',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'technician',
    );
  }
}

class DashboardMetrics {
  final int activeCount;
  final int psbCount;
  final int repairCount;
  final int completedToday;
  final int totalCompleted;
  final int poolTicketCount;
  final int pendingPackageRequests;

  DashboardMetrics({
    required this.activeCount,
    required this.psbCount,
    required this.repairCount,
    required this.completedToday,
    required this.totalCompleted,
    required this.poolTicketCount,
    required this.pendingPackageRequests,
  });

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      activeCount: _toInt(json['active_count']),
      psbCount: _toInt(json['psb_count']),
      repairCount: _toInt(json['repair_count']),
      completedToday: _toInt(json['completed_today']),
      totalCompleted: _toInt(json['total_completed']),
      poolTicketCount: _toInt(json['pool_ticket_count']),
      pendingPackageRequests: _toInt(json['pending_package_requests']),
    );
  }
}

class WorkOrderCustomer {
  final int id;
  final String customerNumber;
  final String name;
  final String phone;
  final String address;
  final double? latitude;
  final double? longitude;
  final String status;
  final String? packageName;
  final String? odpName;
  final int? odpPort;
  final String? pppoeUsername;
  final String? routerName;
  final bool hasGenieacs;
  final String? genieacsDeviceId;
  final String? opticalPowerDbm;

  WorkOrderCustomer({
    required this.id,
    required this.customerNumber,
    required this.name,
    required this.phone,
    required this.address,
    this.latitude,
    this.longitude,
    required this.status,
    this.packageName,
    this.odpName,
    this.odpPort,
    this.pppoeUsername,
    this.routerName,
    this.hasGenieacs = false,
    this.genieacsDeviceId,
    this.opticalPowerDbm,
  });

  factory WorkOrderCustomer.fromJson(Map<String, dynamic> json) {
    return WorkOrderCustomer(
      id: _toInt(json['id']),
      customerNumber: json['customer_number']?.toString() ?? '-',
      name: json['name']?.toString() ?? '-',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '-',
      latitude: _toDoubleOrNull(json['latitude']),
      longitude: _toDoubleOrNull(json['longitude']),
      status: json['status']?.toString() ?? '-',
      packageName: json['package_name']?.toString(),
      odpName: json['odp_name']?.toString(),
      odpPort: json['odp_port'] != null ? _toInt(json['odp_port']) : null,
      pppoeUsername: json['pppoe_username']?.toString(),
      routerName: json['router_name']?.toString(),
      hasGenieacs: json['has_genieacs'] == true,
      genieacsDeviceId: json['genieacs_device_id']?.toString(),
      opticalPowerDbm: json['optical_power_dbm']?.toString(),
    );
  }
}

class TicketReplyItem {
  final int id;
  final String senderType;
  final String senderName;
  final String message;
  final bool isInternal;
  final String createdAt;

  TicketReplyItem({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.message,
    required this.isInternal,
    required this.createdAt,
  });

  factory TicketReplyItem.fromJson(Map<String, dynamic> json) {
    return TicketReplyItem(
      id: _toInt(json['id']),
      senderType: json['sender_type']?.toString() ?? 'customer',
      senderName: json['sender_name']?.toString() ?? 'Sistem',
      message: json['message']?.toString() ?? '',
      isInternal: json['is_internal'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class WorkOrderTicketInfo {
  final int id;
  final String ticketNumber;
  final String subject;
  final String description;
  final String priority;
  final String status;
  final List<TicketReplyItem> replies;

  WorkOrderTicketInfo({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.replies,
  });

  factory WorkOrderTicketInfo.fromJson(Map<String, dynamic> json) {
    final rawReplies = (json['replies'] as List?) ?? [];
    return WorkOrderTicketInfo(
      id: _toInt(json['id']),
      ticketNumber: json['ticket_number']?.toString() ?? '-',
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
      status: json['status']?.toString() ?? 'open',
      replies: rawReplies.map((r) => TicketReplyItem.fromJson(Map<String, dynamic>.from(r))).toList(),
    );
  }
}

class WorkOrderModel {
  final int id;
  final String orderNumber;
  final String type;
  final String title;
  final String description;
  final String status;
  final String scheduledDate;
  final String? opticalPowerDbm;
  final String? completionNotes;
  final String? completedAt;
  final WorkOrderCustomer? customer;
  final WorkOrderTicketInfo? ticket;

  WorkOrderModel({
    required this.id,
    required this.orderNumber,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.scheduledDate,
    this.opticalPowerDbm,
    this.completionNotes,
    this.completedAt,
    this.customer,
    this.ticket,
  });

  bool get isInstallation => type == 'installation';
  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';

  factory WorkOrderModel.fromJson(Map<String, dynamic> json) {
    return WorkOrderModel(
      id: _toInt(json['id']),
      orderNumber: json['order_number']?.toString() ?? '-',
      type: json['type']?.toString() ?? 'repair',
      title: json['title']?.toString() ?? '-',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      scheduledDate: json['scheduled_date']?.toString() ?? '-',
      opticalPowerDbm: json['optical_power_dbm']?.toString(),
      completionNotes: json['completion_notes']?.toString(),
      completedAt: json['completed_at']?.toString(),
      customer: json['customer'] is Map
          ? WorkOrderCustomer.fromJson(Map<String, dynamic>.from(json['customer']))
          : null,
      ticket: json['ticket'] is Map
          ? WorkOrderTicketInfo.fromJson(Map<String, dynamic>.from(json['ticket']))
          : null,
    );
  }
}

class PoolTicketModel {
  final int id;
  final String ticketNumber;
  final String subject;
  final String description;
  final String priority;
  final String status;
  final String createdAt;
  final WorkOrderCustomer? customer;

  PoolTicketModel({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.customer,
  });

  factory PoolTicketModel.fromJson(Map<String, dynamic> json) {
    return PoolTicketModel(
      id: _toInt(json['id']),
      ticketNumber: json['ticket_number']?.toString() ?? '-',
      subject: json['subject']?.toString() ?? '-',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
      status: json['status']?.toString() ?? 'open',
      createdAt: json['created_at']?.toString() ?? '',
      customer: json['customer'] is Map
          ? WorkOrderCustomer.fromJson(Map<String, dynamic>.from(json['customer']))
          : null,
    );
  }
}

class TechPackageRequestModel {
  final int id;
  final String requestNumber;
  final String type;
  final String status;
  final String customerName;
  final String customerNumber;
  final String customerPhone;
  final String customerAddress;
  final String? currentPackageName;
  final String requestedPackageName;
  final double requestedPackagePrice;
  final String? customerNotes;
  final String? adminNotes;
  final String createdAt;

  TechPackageRequestModel({
    required this.id,
    required this.requestNumber,
    required this.type,
    required this.status,
    required this.customerName,
    required this.customerNumber,
    required this.customerPhone,
    required this.customerAddress,
    this.currentPackageName,
    required this.requestedPackageName,
    required this.requestedPackagePrice,
    this.customerNotes,
    this.adminNotes,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  String get typeLabel => type == 'registration' ? 'Pasang Baru' : 'Upgrade Paket';

  factory TechPackageRequestModel.fromJson(Map<String, dynamic> json) {
    final cust = json['customer'] is Map ? Map<String, dynamic>.from(json['customer']) : <String, dynamic>{};
    final currPkg = json['current_package'] is Map ? Map<String, dynamic>.from(json['current_package']) : null;
    final reqPkg = json['requested_package'] is Map ? Map<String, dynamic>.from(json['requested_package']) : <String, dynamic>{};

    return TechPackageRequestModel(
      id: _toInt(json['id']),
      requestNumber: json['request_number']?.toString() ?? '-',
      type: json['type']?.toString() ?? 'registration',
      status: json['status']?.toString() ?? 'pending',
      customerName: cust['name']?.toString() ?? '-',
      customerNumber: cust['customer_number']?.toString() ?? '-',
      customerPhone: cust['phone']?.toString() ?? '-',
      customerAddress: cust['address']?.toString() ?? '-',
      currentPackageName: currPkg?['name']?.toString(),
      requestedPackageName: reqPkg['name']?.toString() ?? '-',
      requestedPackagePrice: _toDoubleOrNull(reqPkg['price']) ?? 0,
      customerNotes: json['customer_notes']?.toString(),
      adminNotes: json['admin_notes']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double? _toDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

