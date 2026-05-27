import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../../core/app_colors.dart';
import 'scan_controller.dart';
import 'scan_service.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ScanService>(
          create: (_) => ScanService(apiService: ApiService()),
        ),
        ChangeNotifierProvider<ScanController>(
          create: (BuildContext context) {
            final ScanController controller = ScanController(
              scanService: context.read<ScanService>(),
            );
            return controller;
          },
        ),
      ],
      child: const _ScanView(),
    );
  }
}

class _ScanView extends StatefulWidget {
  const _ScanView();

  @override
  State<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<_ScanView> {
  late final MobileScannerController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleDetect(
      BuildContext context,
      BarcodeCapture capture,
      ) async {
    final String? qrValue = capture.barcodes.isNotEmpty
        ? capture.barcodes.first.rawValue
        : null;
    final ScanController controller = context.read<ScanController>();

    final bool success = await controller.processScan(qrValue);
    if (!mounted || !success) {
      return;
    }

    await _scannerController.stop();
  }

  Future<void> _rescan() async {
    if (!mounted) return;
    context.read<ScanController>().resetForRescan();
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Background dasar hitam
      body: Consumer<ScanController>(
        builder: (BuildContext context, ScanController controller, _) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // 1. KAMERA FULL SCREEN
              MobileScanner(
                controller: _scannerController,
                onDetect: (BarcodeCapture capture) => _handleDetect(context, capture),
                errorBuilder: (context, exception, child) {
                  controller.setCameraDenied(true);
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Tidak dapat mengakses kamera.\nIzinkan akses kamera di pengaturan perangkat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  );
                },
              ),

              // 2. BINGKAI SCAN OVERLAY (Transparan di tengah)
              _buildScanOverlay(context, controller),

              // 3. APP BAR MELAYANG (Floating Top Bar)
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const Text(
                      'Scan Presensi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        tooltip: 'Flash',
                        onPressed: _scannerController.toggleTorch,
                        icon: ValueListenableBuilder<TorchState>(
                          valueListenable: _scannerController.torchState,
                          builder: (context, state, _) {
                            return Icon(
                              state == TorchState.on ? Icons.flash_on : Icons.flash_off,
                              color: state == TorchState.on ? Colors.yellow : Colors.white,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

               // 4. ANIMASI LOADING (EFEK KACA BLUR)
               if (controller.isSubmitting)
                 Positioned.fill(
                   child: BackdropFilter(
                     filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                     child: Container(
                        color: Colors.black.withValues(alpha: 0.45),
                       child: Center(
                         child: Container(
                           padding: const EdgeInsets.all(32),
                           decoration: BoxDecoration(
                             gradient: const LinearGradient(
                               colors: [Colors.white, Color(0xFFF5FAFF)],
                               begin: Alignment.topCenter,
                               end: Alignment.bottomCenter,
                             ),
                             borderRadius: BorderRadius.circular(28),
                             boxShadow: [
                               BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                 blurRadius: 22,
                                 spreadRadius: 0,
                                 offset: const Offset(0, 12),
                               )
                             ],
                             border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                           ),
                           child: Column(
                             mainAxisSize: MainAxisSize.min,
                             children: [
                               ShaderMask(
                                 shaderCallback: (bounds) => LinearGradient(
                                   colors: [AppColors.primaryBlue, AppColors.primaryBlueLight],
                                   begin: Alignment.topLeft,
                                   end: Alignment.bottomRight,
                                 ).createShader(bounds),
                                 child: const CircularProgressIndicator(
                                   strokeWidth: 3.5,
                                   valueColor: AlwaysStoppedAnimation(Colors.white),
                                 ),
                               ),
                               const SizedBox(height: 28),
                               const Text(
                                 'Memproses Presensi...',
                                 style: TextStyle(
                                   color: Color(0xFF1E293B),
                                   fontWeight: FontWeight.bold,
                                   fontSize: 15,
                                   letterSpacing: 0.3,
                                 ),
                               ),
                             ],
                           ),
                         ),
                       ),
                     ),
                   ),
                 ),

               // 5. KARTU NOTIFIKASI ERROR (Melayang dari bawah)
               AnimatedPositioned(
                 duration: const Duration(milliseconds: 400),
                 curve: Curves.easeOutBack,
                 bottom: controller.errorMessage != null ? 40 : -150,
                 left: 20,
                 right: 20,
                 child: Container(
                   padding: const EdgeInsets.all(18),
                   decoration: BoxDecoration(
                     color: const Color(0xFFEF4444),
                     borderRadius: BorderRadius.circular(20),
                     border: Border.all(color: const Color(0xFFDC2626), width: 1),
                     boxShadow: [
                       BoxShadow(
                         color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                         blurRadius: 16,
                         offset: const Offset(0, 8),
                       )
                     ],
                   ),
                   child: Row(
                     children: [
                       const Icon(Icons.error_outline, color: Colors.white, size: 28),
                       const SizedBox(width: 16),
                       Expanded(
                         child: Text(
                           controller.errorMessage ?? '',
                           style: const TextStyle(
                             color: Colors.white,
                             fontWeight: FontWeight.w600,
                             fontSize: 13,
                           ),
                         ),
                       ),
                     ],
                   ),
                 ),
               ),

               // 6. KARTU NOTIFIKASI SUKSES & TOMBOL AKSI
               AnimatedPositioned(
                 duration: const Duration(milliseconds: 400),
                 curve: Curves.easeOutBack,
                 bottom: controller.lastResult != null ? 40 : -300,
                 left: 20,
                 right: 20,
                 child: controller.lastResult != null
                     ? Container(
                   padding: const EdgeInsets.all(24),
                   decoration: BoxDecoration(
                     gradient: const LinearGradient(
                       colors: [Colors.white, Color(0xFFF4FAFF), Color(0xFFEAF7FF)],
                       begin: Alignment.topLeft,
                       end: Alignment.bottomRight,
                     ),
                     borderRadius: BorderRadius.circular(28),
                     border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                     boxShadow: [
                       BoxShadow(
                         color: AppColors.primaryBlue.withValues(alpha: 0.12),
                         blurRadius: 20,
                         offset: const Offset(0, 10),
                       )
                     ],
                   ),
                   child: Column(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                       Container(
                         padding: const EdgeInsets.all(16),
                         decoration: BoxDecoration(
                           gradient: LinearGradient(
                             colors: [const Color(0xFF10B981).withValues(alpha: 0.15), const Color(0xFF6EE7B7).withValues(alpha: 0.1)],
                             begin: Alignment.topLeft,
                             end: Alignment.bottomRight,
                           ),
                           shape: BoxShape.circle,
                           boxShadow: [
                             BoxShadow(
                               color: const Color(0xFF10B981).withValues(alpha: 0.15),
                               blurRadius: 12,
                               offset: const Offset(0, 4),
                             ),
                           ],
                         ),
                         child: const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 52),
                       ),
                       const SizedBox(height: 18),
                       const Text(
                         'Presensi Berhasil!',
                         style: TextStyle(
                           fontSize: 20,
                           fontWeight: FontWeight.bold,
                           color: Color(0xFF1E293B),
                           letterSpacing: 0.2,
                         ),
                       ),
                       const SizedBox(height: 20),
                       Container(
                         padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                         decoration: BoxDecoration(
                           color: Colors.white.withValues(alpha: 0.65),
                           borderRadius: BorderRadius.circular(16),
                           border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                         ),
                         child: Row(
                           mainAxisAlignment: MainAxisAlignment.spaceAround,
                           children: [
                             _buildResultInfo('Status', controller.lastResult!.statusLabel, Icons.how_to_reg),
                             Container(width: 1, height: 32, color: AppColors.border.withValues(alpha: 0.4)),
                             _buildResultInfo('Waktu', controller.lastResult!.time, Icons.access_time),
                           ],
                         ),
                       ),
                       const SizedBox(height: 28),
                       SizedBox(
                         width: double.infinity,
                         child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(true),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: AppColors.primaryBlue,
                             foregroundColor: Colors.white,
                             padding: const EdgeInsets.symmetric(vertical: 16),
                             elevation: 4,
                             shadowColor: AppColors.primaryBlue.withValues(alpha: 0.35),
                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                           ),
                           child: const Text(
                             'Kembali ke Dashboard',
                             style: TextStyle(
                               fontSize: 15,
                               fontWeight: FontWeight.w700,
                               letterSpacing: 0.3,
                             ),
                           ),
                         ),
                       ),
                       const SizedBox(height: 14),
                       SizedBox(
                         width: double.infinity,
                         child: OutlinedButton(
                           onPressed: _rescan,
                           style: OutlinedButton.styleFrom(
                             padding: const EdgeInsets.symmetric(vertical: 16),
                             side: BorderSide(color: AppColors.primaryBlue, width: 1.5),
                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                           ),
                           child: Text(
                             'Scan Ulang',
                             style: TextStyle(
                               fontSize: 15,
                               color: AppColors.primaryBlue,
                               fontWeight: FontWeight.w700,
                               letterSpacing: 0.3,
                             ),
                           ),
                         ),
                       ),
                     ],
                   ),
                 )
                     : const SizedBox.shrink(),
               ),
            ],
          );
        },
      ),
    );
  }

   // Widget Bantuan untuk menampilkan info hasil presensi (sukses)
   Widget _buildResultInfo(String label, String value, IconData icon) {
     return Column(
       mainAxisSize: MainAxisSize.min,
       children: [
         Icon(icon, color: AppColors.textSecondary, size: 22),
         const SizedBox(height: 6),
         Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
         const SizedBox(height: 2),
         Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
       ],
     );
   }

  // Desain Frame Kotak Scanner
  Widget _buildScanOverlay(BuildContext context, ScanController controller) {
    final double scanAreaSize = MediaQuery.of(context).size.width * 0.70;

    return IgnorePointer(
      child: Stack(
        children: [
             // Efek Gelap di luar kotak
             ColorFiltered(
               colorFilter: ColorFilter.mode(
                 Colors.black.withValues(alpha: 0.6),
                 BlendMode.srcOut,
               ),
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),
                Center(
                  child: Container(
                    width: scanAreaSize,
                    height: scanAreaSize,
                    decoration: BoxDecoration(
                      color: Colors.red, // Bagian transparan tembus pandang
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ],
            ),
          ),
           // Garis Bingkai Putih
           Center(
             child: Container(
               width: scanAreaSize,
               height: scanAreaSize,
               decoration: BoxDecoration(
                 border: Border.all(
                   color: Colors.white.withValues(alpha: 0.85),
                   width: 2.5,
                 ),
                 borderRadius: BorderRadius.circular(24),
                 boxShadow: [
                   BoxShadow(
                     color: Colors.white.withValues(alpha: 0.15),
                     blurRadius: 16,
                     spreadRadius: 4,
                   ),
                 ],
               ),
             ),
           ),
           // Teks Petunjuk di bawah bingkai
           Positioned(
             bottom: MediaQuery.of(context).size.height * 0.25,
             left: 0,
             right: 0,
             child: Column(
               children: [
                 const Text(
                   'Arahkan kamera ke QR Code',
                   style: TextStyle(
                     color: Colors.white,
                     fontSize: 17,
                     fontWeight: FontWeight.w700,
                     letterSpacing: 0.2,
                     shadows: [
                       Shadow(
                         color: Colors.black54,
                         blurRadius: 6,
                         offset: Offset(0, 2),
                       ),
                     ],
                   ),
                   textAlign: TextAlign.center,
                 ),
               ],
             ),
           ),
        ],
      ),
    );
  }
}