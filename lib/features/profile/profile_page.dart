import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../../core/app_colors.dart';
import '../auth/auth_service.dart';
import '../auth/login_page.dart';
import 'profile_controller.dart';
import 'profile_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ProfileService>(create: (_) => ProfileService(apiService: apiService)),
        ChangeNotifierProvider<ProfileController>(
          create: (context) => ProfileController(
            profileService: context.read<ProfileService>(),
          )..loadUserProfile(),
        ),
      ],
      child: _ProfileView(authService: authService, apiService: apiService),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ProfileController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.errorMessage != null && controller.userData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: controller.loadUserProfile,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (controller.userData == null) {
            return const SizedBox.shrink();
          }

          final user = controller.userData!;

          return CustomScrollView(
            slivers: [
              // Profile Header (gradient lebih lembut, avatar dengan Hero dan elevation)
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFEAF7FF),
                        Color(0xFFF7FBFF),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Avatar dengan Hero untuk transisi ke halaman lain
                        Hero(
                          tag: 'profile-avatar',
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                  color: AppColors.primaryBlue.withAlpha(60),
                                  width: 3,
                                ),
                                boxShadow: AppColors.elevatedShadow,
                              ),
                              child: Center(
                                child: Text(
                                  _getAvatarInitial(user.name),
                                  style: const TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0EA5E9),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Name
                        Text(
                          user.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // NIS & Kelas
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Text(
                                'NIS: ${user.nis}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary.withAlpha(220),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Text(
                                'Kelas: ${user.kelas}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary.withAlpha(220),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Profile Information Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Pribadi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildProfileInfoCard(
                        icon: Icons.person_outline,
                        label: 'Nama Lengkap',
                        value: user.name,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileInfoCard(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileInfoCard(
                        icon: Icons.badge_outlined,
                        label: 'NIS',
                        value: user.nis,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileInfoCard(
                        icon: Icons.school_outlined,
                        label: 'Kelas',
                        value: user.kelas,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileInfoCard(
                        icon: Icons.phone_outlined,
                        label: 'Nomor Telepon',
                        value: user.phone,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileInfoCard(
                        icon: Icons.location_on_outlined,
                        label: 'Alamat',
                        value: user.address,
                      ),
                    ],
                  ),
                ),
              ),

              // Action Buttons Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text(
                        'Keamanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildActionButton(
                        icon: Icons.lock_outline,
                        label: 'Ganti Password',
                        onPressed: () => _showChangePasswordDialog(context), // Menggunakan context utama
                        color: const Color(0xFF2196F3),
                      ),
                      const SizedBox(height: 12),

                      _buildActionButton(
                        icon: Icons.logout,
                        label: 'Logout',
                        onPressed: () => _showLogoutDialog(context, controller),
                        color: const Color(0xFFE63946),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 24),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1A4B7F).withAlpha(50),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF1A4B7F),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withAlpha(220),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(100),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext mainContext) {
    // 🚨 BACA PROVIDER DI SINI (Memakai context utama dari ProfilePage)
    final profileController = mainContext.read<ProfileController>();
    profileController.clearError();

    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool isSubmitting = false; // State untuk animasi loading

    showDialog(
      context: mainContext,
      barrierDismissible: false, // Dialog tidak bisa ditutup sembarangan saat loading
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
           builder: (stateContext, setState) {
             return AlertDialog(
               title: const Text('Ganti Password'),
               shape: RoundedRectangleBorder(
                 borderRadius: BorderRadius.circular(20),
               ),
               backgroundColor: Colors.white,
               surfaceTintColor: Colors.white,
               content: SingleChildScrollView(
                 child: Column(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     TextField(
                       controller: oldPasswordController,
                       obscureText: obscureOld,
                       enabled: !isSubmitting,
                       decoration: InputDecoration(
                         labelText: 'Password Lama',
                         hintText: 'Masukkan password lama',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                         enabledBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
                         ),
                         focusedBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.primaryBlue, width: 2),
                         ),
                         labelStyle: TextStyle(color: AppColors.textSecondary),
                         suffixIcon: IconButton(
                           onPressed: () => setState(() => obscureOld = !obscureOld),
                           icon: Icon(
                             obscureOld ? Icons.visibility_off : Icons.visibility,
                             color: AppColors.primaryBlue,
                           ),
                         ),
                       ),
                     ),
                     const SizedBox(height: 16),
                     TextField(
                       controller: newPasswordController,
                       obscureText: obscureNew,
                       enabled: !isSubmitting,
                       decoration: InputDecoration(
                         labelText: 'Password Baru',
                         hintText: 'Masukkan password baru (min 6 karakter)',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                         enabledBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
                         ),
                         focusedBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.primaryBlue, width: 2),
                         ),
                         labelStyle: TextStyle(color: AppColors.textSecondary),
                         suffixIcon: IconButton(
                           onPressed: () => setState(() => obscureNew = !obscureNew),
                           icon: Icon(
                             obscureNew ? Icons.visibility_off : Icons.visibility,
                             color: AppColors.primaryBlue,
                           ),
                         ),
                       ),
                     ),
                     const SizedBox(height: 16),
                     TextField(
                       controller: confirmPasswordController,
                       obscureText: obscureConfirm,
                       enabled: !isSubmitting,
                       decoration: InputDecoration(
                         labelText: 'Konfirmasi Password',
                         hintText: 'Masukkan ulang password baru',
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                         enabledBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
                         ),
                         focusedBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                           borderSide: BorderSide(color: AppColors.primaryBlue, width: 2),
                         ),
                         labelStyle: TextStyle(color: AppColors.textSecondary),
                         suffixIcon: IconButton(
                           onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                           icon: Icon(
                             obscureConfirm ? Icons.visibility_off : Icons.visibility,
                             color: AppColors.primaryBlue,
                           ),
                         ),
                       ),
                     ),
                   ],
                 ),
               ),
               actions: [
                 TextButton(
                   onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                   child: Text(
                     'Batal',
                     style: TextStyle(
                       color: AppColors.textSecondary,
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                 ),
                 ElevatedButton.icon(
                   onPressed: isSubmitting
                       ? null
                       : () async {
                     // Validasi UI Lokal
                     if (newPasswordController.text != confirmPasswordController.text) {
                       ScaffoldMessenger.of(mainContext).showSnackBar(
                         SnackBar(
                           content: const Text('Password baru tidak cocok'),
                           backgroundColor: AppColors.error,
                           behavior: SnackBarBehavior.floating,
                         ),
                       );
                       return;
                     }

                     // Aktifkan Loading Animasi
                     setState(() => isSubmitting = true);

                     // Ambil properti dari context utama sebelum masuk ke fungsi async
                     final nav = Navigator.of(dialogContext);
                     final messenger = ScaffoldMessenger.of(mainContext);

                     // Tembak API
                     final success = await profileController.changePassword(
                       oldPassword: oldPasswordController.text,
                       newPassword: newPasswordController.text,
                     );

                     if (!stateContext.mounted) return;

                     // Matikan Loading Animasi
                     setState(() => isSubmitting = false);

                     if (success) {
                       nav.pop(); // Tutup dialog
                       messenger.showSnackBar(
                         SnackBar(
                           content: const Text('Password berhasil diubah'),
                           backgroundColor: AppColors.success,
                           behavior: SnackBarBehavior.floating,
                         ),
                       );
                     } else {
                       // Tampilkan pesan error dari backend
                       messenger.showSnackBar(
                         SnackBar(
                           content: Text(profileController.errorMessage ?? 'Gagal mengubah password'),
                           backgroundColor: AppColors.error,
                           behavior: SnackBarBehavior.floating,
                         ),
                       );
                     }
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: AppColors.primaryBlue,
                     foregroundColor: Colors.white,
                     shape: RoundedRectangleBorder(
                       borderRadius: BorderRadius.circular(10),
                     ),
                   ),
                   icon: isSubmitting ? null : const Icon(Icons.check),
                   label: isSubmitting
                       ? SizedBox(
                         width: 16,
                         height: 16,
                         child: CircularProgressIndicator(
                           color: Colors.white,
                           strokeWidth: 2.5,
                         ),
                       )
                       : const Text(
                         'Ubah Password',
                         style: TextStyle(fontWeight: FontWeight.w700),
                       ),
                 ),
               ],
             );
           },
         );
      },
    );
  }

  void _showLogoutDialog(BuildContext mainContext, ProfileController controller) {
    showDialog(
      context: mainContext,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Konfirmasi Logout'),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi?',
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Batal',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final nav = Navigator.of(mainContext, rootNavigator: true);

                await controller.logout();
                await widget.authService.logout();

                if (!mounted) return;

                nav.pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => LoginPage(
                      authService: widget.authService,
                      apiService: widget.apiService,
                    ),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getAvatarInitial(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
    }
    return name[0].toUpperCase();
  }
}