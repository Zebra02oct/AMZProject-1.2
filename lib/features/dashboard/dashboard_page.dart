import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../auth/auth_service.dart';
import '../profile/profile_page.dart';
import '../scan/scan_page.dart';
import 'dashboard_controller.dart';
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

class _DashboardViewState extends State<_DashboardView> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        backgroundColor: const Color(0xFF1A4B7F),
      ),
      body: Consumer<DashboardController>(
        builder: (context, controller, _) {
          if (controller.isLoading && controller.userData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat data...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (controller.error != null && controller.userData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    controller.error ?? 'Terjadi kesalahan',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: controller.loadDashboardData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: _buildDashboard(context, controller),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF1A4B7F),
        unselectedItemColor: Colors.grey[400],
        onTap: (int index) async {
          if (index == 1) {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ScanPage()),
            );
            return;
          }

          if (index == 3) {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfilePage(
                  authService: widget.authService,
                  apiService: widget.apiService,
                ),
              ),
            );
            return;
          }

          setState(() => _selectedIndex = index);
        },
        items: const [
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
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF1A4B7F), const Color(0xFF2E5FA3)],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: _buildGreetingHeader(controller),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildAttendanceStatusCard(controller),
                const SizedBox(height: 20),
                _buildQuickActionsSection(context),
                const SizedBox(height: 20),
                _buildInfoSection(),
                const SizedBox(height: 20),
                _buildRecentHistorySection(controller),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingHeader(DashboardController controller) {
    final userName = controller.userData?.name ?? 'Siswa';
    final kelas = controller.userData?.kelas ?? '-';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Halo,', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(userName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(50)),
                ),
                child: Text('Kelas $kelas',
                    style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(220), fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(25),
            border: Border.all(color: Colors.white.withAlpha(100), width: 2),
          ),
          child: Center(
            child: Text(_getInitial(userName),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceStatusCard(DashboardController controller) {
    final status = controller.todayStatus;
    final statusColor = status?.getStatusColor() ?? Colors.grey;
    final statusLabel = status?.getStatusLabel() ?? 'Memuat...';
    final statusIcon = status?.getStatusIcon() ?? Icons.help;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [statusColor, statusColor.withAlpha(220)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: statusColor.withAlpha(100), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('Status Presensi Hari Ini', style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(200), fontWeight: FontWeight.w500)),
          const SizedBox(height: 20),
          Icon(statusIcon, size: 56, color: Colors.white),
          const SizedBox(height: 16),
          Text(statusLabel, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Aksi Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildActionCard(Icons.qr_code_2, 'Scan QR', () async => await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanPage())), const Color(0xFF2196F3))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(Icons.history, 'Riwayat', () => setState(() => _selectedIndex = 2), const Color(0xFF4CAF50))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(Icons.person, 'Profil', () async => await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProfilePage(authService: widget.authService, apiService: widget.apiService))), const Color(0xFFFF9800))),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(IconData icon, String label, VoidCallback onTap, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withAlpha(220)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: color.withAlpha(100), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Icon(icon, color: Colors.white, size: 28), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white))],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
      child: Row(
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF2196F3).withAlpha(50), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.info_outline, color: Color(0xFF2196F3), size: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Presensi Terbuka', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
                const SizedBox(height: 2),
                Text('Presensi akan terbuka saat guru memulai sesi', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHistorySection(DashboardController controller) {
    final history = controller.recentHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        if (history.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
            child: Center(
              child: Column(children: [
                Icon(Icons.history, size: 48, color: Colors.grey[300]),
                const SizedBox(height: 12),
                Text('Belum ada riwayat presensi', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ]),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length > 5 ? 5 : history.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _buildHistoryItemCard(history[index]),
          ),
      ],
    );
  }

  Widget _buildHistoryItemCard(AttendanceHistory item) {
    final statusColor = item.getStatusColor();
    final statusLabel = item.getStatusLabel();
    final statusIcon = item.getStatusIcon();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[200]!, width: 1)),
      child: Row(
        children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: statusColor.withAlpha(50), borderRadius: BorderRadius.circular(8)), child: Icon(statusIcon, color: statusColor, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.date, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
                const SizedBox(height: 2),
                Text('Status: ${item.status}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withAlpha(50), borderRadius: BorderRadius.circular(8)),
            child: Text(statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
          ),
        ],
      ),
    );
  }

  String _getInitial(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    return parts.length >= 2 ? (parts[0][0] + parts[parts.length - 1][0]).toUpperCase() : name[0].toUpperCase();
  }
}

