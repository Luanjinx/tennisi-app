import 'package:flutter/material.dart';
import 'package:isp_technician_app/config/app_config.dart';
import 'package:isp_technician_app/screens/dashboard_screen.dart';
import 'package:isp_technician_app/screens/monitoring_screen.dart';
import 'package:isp_technician_app/screens/package_requests_screen.dart';
import 'package:isp_technician_app/screens/pool_tickets_screen.dart';
import 'package:isp_technician_app/screens/profile_screen.dart';
import 'package:isp_technician_app/widgets/confirm_exit_dialog.dart';

class TechnicianMainScreen extends StatefulWidget {
  const TechnicianMainScreen({super.key});

  @override
  State<TechnicianMainScreen> createState() => _TechnicianMainScreenState();
}

class _TechnicianMainScreenState extends State<TechnicianMainScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TechnicianDashboardScreen(onNavigateTab: _selectTab),
      const PoolTicketsScreen(),
      const TechPackageRequestsScreen(),
      const TechnicianMonitoringScreen(),
      const TechnicianProfileScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) confirmTechAppExit(context);
      },
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          backgroundColor: Colors.white,
          indicatorColor: TechColors.primary.withValues(alpha: 0.2),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded, color: TechColors.primaryAccent),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(Icons.support_agent_outlined),
              selectedIcon: Icon(Icons.support_agent_rounded, color: TechColors.primaryAccent),
              label: 'Pool Tiket',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check_rounded, color: TechColors.primaryAccent),
              label: 'Pengajuan',
            ),
            NavigationDestination(
              icon: Icon(Icons.monitor_heart_outlined),
              selectedIcon: Icon(Icons.monitor_heart_rounded, color: TechColors.primaryAccent),
              label: 'Monitor',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: TechColors.primaryAccent),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

