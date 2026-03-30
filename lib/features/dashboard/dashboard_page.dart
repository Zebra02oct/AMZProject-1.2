import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../auth/auth_service.dart';
import '../auth/login_page.dart';
import '../scan/scan_page.dart';
import 'dashboard_controller.dart';
import 'dashboard_debug_page.dart';
import 'dashboard_service.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DashboardService>(
          create: (_) => DashboardService(apiService: apiService),
        ),
        ChangeNotifierProvider<DashboardController>(
          create: (context) {
            final DashboardController controller = DashboardController(
              dashboardService: context.read<DashboardService>(),
            );
            controller.loadDashboardData();
            return controller;
          },
        ),
      ],
      child: _DashboardView(authService: authService, apiService: apiService),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView({required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  int _selectedIndex = 0;

  Future<void> _logout(BuildContext context) async {
    await widget.authService.logout();
    if (!context.mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(authService: widget.authService, apiService: widget.apiService),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (String value) async {
              if (value == 'logout') {
                await _logout(context);
              } else if (value == 'debug') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DashboardDebugPage(apiService: widget.apiService),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'debug',
                child: Text('🔧 Debug'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<DashboardController>(
        builder: (context, controller, _) {
          if (controller.isLoading && controller.userData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.error != null && controller.userData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    controller.error ?? 'Terjadi kesalahan',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: controller.loadDashboardData,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          return _buildDashboard(context, controller);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) async {
          if (index == 1) {
            await Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const ScanPage()));
            return;
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_2), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, DashboardController controller) {
    return RefreshIndicator(
      onRefresh: () => controller.loadDashboardData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header with greeting
              _buildHeader(controller),
              const SizedBox(height: 24),

              // Today's attendance status card
              _buildAttendanceStatusCard(controller),
              const SizedBox(height: 24),

              // Scan QR button
              _buildScanQRButton(context),
              const SizedBox(height: 24),

              // Info box
              _buildInfoBox(),
              const SizedBox(height: 24),

              // Recent history
              _buildRecentHistory(controller),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(DashboardController controller) {
    final String userName = controller.userData?.name ?? 'Siswa';
    final String kelas = controller.userData?.kelas ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Text('Halo, ', style: TextStyle(fontSize: 20)),
            Text(
              userName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text(' 👋', style: TextStyle(fontSize: 24)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Kelas: $kelas',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAttendanceStatusCard(DashboardController controller) {
    final AttendanceStatus? status = controller.todayStatus;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            const Text(
              'Status Hari Ini',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            if (status != null)
              Column(
                children: <Widget>[
                  Icon(
                    status.getStatusIcon(),
                    size: 48,
                    color: status.getStatusColor(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    status.getStatusLabel(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: status.getStatusColor(),
                    ),
                  ),
                ],
              )
            else
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildScanQRButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ScanPage()));
      },
      icon: const Icon(Icons.qr_code_2),
      label: const Text('Scan QR Presensi'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info, color: Colors.blue.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Presensi dibuka saat guru memulai sesi. Pastikan kamu berada di area sekolah.',
              style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHistory(DashboardController controller) {
    final List<AttendanceHistory> history = controller.recentHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Riwayat Terakhir',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Belum ada riwayat presensi',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final AttendanceHistory item = history[index];
              return _buildHistoryItem(item);
            },
          ),
      ],
    );
  }

  Widget _buildHistoryItem(AttendanceHistory item) {
    final Color statusColor = item.getStatusColor();
    final String statusLabel = item.getStatusLabel();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(item.date, style: const TextStyle(fontSize: 14)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
