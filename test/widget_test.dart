import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/main.dart';
import 'package:isp_technician_app/models/technician_models.dart';
import 'package:isp_technician_app/services/technician_api_service.dart';

void main() {
  testWidgets('Technician app renders login screen and validates empty fields', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await TechnicianApiService().init();

    await tester.pumpWidget(const NetSpeedTechnicianApp());
    await tester.pumpAndSettle();

    expect(find.text('NetSpeed Teknisi'), findsOneWidget);
    expect(find.text('Masuk ke Portal Teknisi'), findsOneWidget);

    await tester.tap(find.text('Masuk ke Portal Teknisi'));
    await tester.pump();

    expect(find.text('Email/No HP dan password wajib diisi.'), findsOneWidget);
  });

  test('Technician models parse dashboard metrics, work order, and package request json', () {
    final metrics = DashboardMetrics.fromJson({
      'active_count': 3,
      'psb_count': 1,
      'repair_count': 2,
      'completed_today': 4,
      'total_completed': 20,
      'pool_ticket_count': 5,
      'pending_package_requests': 2,
    });
    expect(metrics.activeCount, 3);
    expect(metrics.poolTicketCount, 5);
    expect(metrics.pendingPackageRequests, 2);

    final order = WorkOrderModel.fromJson({
      'id': 11,
      'order_number': 'SPK-202611-0001',
      'type': 'installation',
      'title': 'Pasang Baru Budi',
      'status': 'pending',
      'scheduled_date': '2026-11-26',
      'customer': {
        'id': 9,
        'customer_number': '70010020',
        'name': 'Budi',
        'phone': '6281234567890',
        'address': 'Jl. Merdeka No. 1',
        'status': 'pending',
        'package_name': 'Home 30M',
        'odp_name': 'ODP-01',
        'odp_port': 2,
      },
    });
    expect(order.isInstallation, true);
    expect(order.customer?.odpName, 'ODP-01');
    expect(order.customer?.odpPort, 2);

    final req = TechPackageRequestModel.fromJson({
      'id': 7,
      'request_number': 'REQ-01',
      'type': 'upgrade',
      'status': 'pending',
      'customer': {
        'name': 'Ani',
        'customer_number': '70010021',
        'phone': '6281111111',
        'address': 'Jl. Mawar',
      },
      'current_package': {'name': '20M'},
      'requested_package': {'name': '50M', 'price': 200000},
    });
    expect(req.typeLabel, 'Upgrade Paket');
    expect(req.currentPackageName, '20M');
    expect(req.requestedPackagePrice, 200000);
  });

  test('TechnicianApiService persists updated server baseUrl', () async {
    SharedPreferences.setMockInitialValues({});
    await TechnicianApiService().setBaseUrl('https://billing.example.com/');

    expect(TechConfig.baseUrl, equals('https://billing.example.com'));
  });
}
