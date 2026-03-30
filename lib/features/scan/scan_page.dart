import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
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
            controller.checkLocationStatus();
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
    if (!mounted) {
      return;
    }

    context.read<ScanController>().resetForRescan();
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Presensi'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Flash',
            onPressed: _scannerController.toggleTorch,
            icon: ValueListenableBuilder<TorchState>(
              valueListenable: _scannerController.torchState,
              builder: (BuildContext context, TorchState state, _) {
                return Icon(
                  state == TorchState.on ? Icons.flash_on : Icons.flash_off,
                );
              },
            ),
          ),
        ],
      ),
      body: Consumer<ScanController>(
        builder: (BuildContext context, ScanController controller, _) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              MobileScanner(
                controller: _scannerController,
                onDetect: (BarcodeCapture capture) =>
                    _handleDetect(context, capture),
                errorBuilder:
                    (
                      BuildContext context,
                      MobileScannerException exception,
                      Widget? child,
                    ) {
                      controller.setCameraDenied(true);
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Tidak dapat mengakses kamera',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      );
                    },
              ),
              _buildScanFrame(),
              _buildBottomPanel(context, controller),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScanFrame() {
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 3),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context, ScanController controller) {
    final ScanAttendanceResult? result = controller.lastResult;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.transparent, Colors.black87],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Arahkan kamera ke QR Code yang ditampilkan oleh guru',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              controller.isLocationReady
                  ? 'Lokasi: siap'
                  : 'Lokasi: belum siap',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            if (controller.isSubmitting) ...<Widget>[
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Memproses presensi...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ],
            if (controller.errorMessage != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (result != null) ...<Widget>[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: <Widget>[
                    const Text(
                      'Presensi berhasil',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${result.statusLabel}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      'Waktu: ${result.time}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kembali ke Dashboard'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _rescan,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Scan Ulang'),
              ),
            ],
            if (controller.isCameraDenied) ...<Widget>[
              const SizedBox(height: 12),
              const Text(
                'Aplikasi membutuhkan akses kamera dan lokasi untuk melakukan presensi',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
