import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../../core/app_colors.dart';
import '../auth/auth_service.dart';
import '../history/history_page.dart';
import '../profile/profile_page.dart';
import '../scan/scan_page.dart';
import 'widgets/greeting_header.dart';
import 'widgets/status_card.dart';
import 'widgets/action_card.dart';
import 'widgets/history_item.dart';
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
        Provider<DashboardService>(create: (_) => DashboardService(apiService: apiService)),
        ChangeNotifierProvider<DashboardController>(create: (context) {
          final controller = DashboardController(dashboardService: context.read<DashboardService>());
          controller.loadDashboardData();
          return controller;
        }),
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
  int? _pressedNavIndex;
  late AnimationController _pageAnimController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late AnimationController _navItemAnimController;

  @override
  void initState() {
    super.initState();
    _pageAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(parent: _pageAnimController, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _pageAnimController, curve: Curves.easeOutCubic));
    _pageAnimController.forward();

    _navItemAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _updateNavigation(int newIndex) {
    if (_selectedIndex != newIndex) {
      _navItemAnimController.forward(from: 0.0);
    }
    setState(() => _selectedIndex = newIndex);
  }

  Future<void> _navigateToPage(Widget page, int pageIndex) async {
    _updateNavigation(pageIndex);
    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    // Animate back to Home with smooth transition
    if (mounted) {
      _updateNavigation(0);
    }
  }

  @override
  void dispose() {
    _pageAnimController.dispose();
    _navItemAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color skyBlue = AppColors.primaryBlue;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Consumer<DashboardController>(builder: (context, controller, _) {
        if (controller.isLoading && controller.userData == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(color: skyBlue, strokeWidth: 3),
                ),
                const SizedBox(height: 16),
                Text('Menyiapkan Dashboard...', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
              ],
            ),
          );
        }

        return FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.dashboardBackgroundGradient),
            child: Stack(
              children: [
                Positioned(
                  top: -70,
                  right: -50,
                  child: _buildBackdropOrb(const Color(0xFFBFEAFF), 180, 180, 0.42),
                ),
                Positioned(
                  top: 110,
                  left: -60,
                  child: _buildBackdropOrb(const Color(0xFFDDF5FF), 140, 140, 0.55),
                ),
                RefreshIndicator(
                  onRefresh: () => controller.loadDashboardData(),
                  color: skyBlue,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // 1. CLEAN HEADER (BRIGHT BLUE WHITE THEME)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                          decoration: BoxDecoration(
                            gradient: AppColors.dashboardHeroGradient,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(32),
                              bottomRight: Radius.circular(32),
                            ),
                            border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: GreetingHeader(controller: controller),
                        ),
                      ),

                      // 2. FLOATING STATUS CARD
                      SliverToBoxAdapter(
                        child: Transform.translate(
                          offset: const Offset(0, -24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: SlideTransition(
                              position: _slideAnimation,
                              child: StatusCard(controller: controller),
                            ),
                          ),
                        ),
                      ),

                      if (controller.error != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                            child: _buildErrorBanner(context, controller),
                          ),
                        ),

                      // 3. MAIN CONTENT
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _buildSectionTitle('Menu Utama'),
                            const SizedBox(height: 16),
                            _buildQuickActions(context, skyBlue),
                            const SizedBox(height: 32),
                            _buildAttendanceScore(controller, skyBlue),
                            const SizedBox(height: 32),
                            _buildSectionTitle('Aktivitas Terbaru'),
                            const SizedBox(height: 16),
                            _buildRecentHistory(controller, skyBlue),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: _buildBottomNav(skyBlue),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B), letterSpacing: 0.4),
    );
  }

  Widget _buildErrorBanner(BuildContext context, DashboardController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFCD34D).withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data dashboard belum sepenuhnya dimuat',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.error!,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: controller.loadDashboardData,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Coba Lagi'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFD97706),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Color color) {
    return SizedBox(
      height: 88,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ActionCard(
              icon: Icons.qr_code_scanner_rounded,
              label: 'Scan QR',
              onTap: () => _navigateToPage(const ScanPage(), 1),
              color: color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ActionCard(
              icon: Icons.history_rounded,
              label: 'Riwayat',
              onTap: () => _navigateToPage(const HistoryPage(), 2),
              color: const Color(0xFF6366F1), // Indigo
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ActionCard(
              icon: Icons.person_rounded,
              label: 'Profil',
              onTap: () => _navigateToPage(ProfilePage(authService: widget.authService, apiService: widget.apiService), 3),
              color: const Color(0xFFF59E0B), // Amber
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceScore(DashboardController controller, Color color) {
    final scoreData = controller.attendanceScore;
    if (scoreData == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF38BDF8), Color(0xFFEAF7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 12),
          )
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  value: scoreData.score / 100,
                  strokeWidth: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    color: Colors.white,
                ),
              ),
              Text(
                '${scoreData.score.toInt()}%',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Skor Kehadiran', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  'Rank: ${scoreData.tier}',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Color(0xFFFBBF24), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHistory(DashboardController controller, Color color) {
    final history = controller.todayHistory;
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey[100]!),
        ),
        child: Column(
          children: [
            Icon(Icons.history_toggle_off_rounded, size: 54, color: Colors.grey[200]),
            const SizedBox(height: 16),
            Text('Belum ada aktivitas presensi', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          ],
        ),
      );
    }
    return Column(
      children: history.take(3).map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: HistoryItem(item: item),
      )).toList(),
    );
  }

  Widget _buildBottomNav(Color color) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFF5FAFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.grid_view_rounded,
                label: 'Home',
                activeColor: color,
                onTap: () async {
                  _updateNavigation(0);
                },
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.qr_code_scanner_rounded,
                label: 'Scan',
                activeColor: color,
                onTap: () async {
                  await _navigateToPage(const ScanPage(), 1);
                },
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.history_rounded,
                label: 'Riwayat',
                activeColor: color,
                onTap: () async {
                  await _navigateToPage(const HistoryPage(), 2);
                },
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.person_outline_rounded,
                label: 'Profil',
                activeColor: color,
                onTap: () async {
                  await _navigateToPage(ProfilePage(authService: widget.authService, apiService: widget.apiService), 3);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Color activeColor,
    required Future<void> Function() onTap,
  }) {
    final bool isSelected = _selectedIndex == index;
    final bool isPressed = _pressedNavIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressedNavIndex = index),
        onTapCancel: () => setState(() => _pressedNavIndex = null),
        onTapUp: (_) async {
          setState(() => _pressedNavIndex = null);
          await onTap();
        },
        child: AnimatedScale(
          scale: isPressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(vertical: isSelected ? 10 : 8),
            decoration: BoxDecoration(
              color: isSelected ? activeColor.withValues(alpha: 0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [AppColors.primaryBlue, AppColors.primaryBlueLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isSelected ? null : Colors.transparent,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primaryBlue.withValues(alpha: 0.22),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isSelected ? Colors.white : AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primaryBlueDark : AppColors.textHint,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackdropOrb(Color color, double width, double height, double opacity) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0.0)],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}
