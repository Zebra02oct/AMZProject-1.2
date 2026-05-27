import 'package:flutter/foundation.dart';

import 'scan_service.dart';

class ScanController extends ChangeNotifier {
  ScanController({required ScanService scanService})
      : _scanService = scanService;

  final ScanService _scanService;

  bool _isSubmitting = false;
  bool _isCameraDenied = false;
  bool _isScanLocked = false;
  String? _errorMessage;
  String? _successMessage;
  String? _lastScannedCode;
  ScanAttendanceResult? _lastResult;

  bool get isSubmitting => _isSubmitting;
  bool get isCameraDenied => _isCameraDenied;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get lastScannedCode => _lastScannedCode;
  ScanAttendanceResult? get lastResult => _lastResult;

  Future<void> checkLocationStatus() async {
    // GPS disabled - tidak ada pemeriksaan lokasi
    // Presensi dapat dilakukan tanpa validasi GPS
  }

  void setCameraDenied(bool value) {
    if (_isCameraDenied == value) return;
    _isCameraDenied = value;
    notifyListeners();
  }

  Future<bool> processScan(String? qrValue) async {
    // Jika sedang loading atau kamera masih terkunci, abaikan scan baru
    if (_isSubmitting || _isScanLocked) return false;

    final String qrCode = (qrValue ?? '').trim();
    if (qrCode.isEmpty) return false; // Abaikan QR kosong tanpa error berlebihan

    // 1. Kunci Kamera & Munculkan Layar Loading
    _errorMessage = null;
    _successMessage = null;
    _lastScannedCode = qrCode;
    _isSubmitting = true; // Memicu UI "Memproses Presensi..."
    _isScanLocked = true; // Kunci segera agar tidak double scan
    notifyListeners();

    try {
      final ScanAttendanceResult result = await _scanService.submitAttendance(
        qrCode: qrCode,
      );

      _lastResult = result;
      _successMessage = result.message;

      return true;

    } on ScanException catch (e) {
      _errorMessage = e.message;
      _autoResetAfterError();
      return false;

    } catch (e) {
      _errorMessage = 'Terjadi kesalahan sistem, silakan coba lagi.';
      _autoResetAfterError();
      return false;

    } finally {
      // Pastikan loading selalu dimatikan di akhir
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Fungsi bantuan untuk memberikan waktu siswa membaca error, lalu mereset UI
  void _autoResetAfterError() {
    // Tunda 3 detik agar pesan melayang bisa terbaca
    Future.delayed(const Duration(seconds: 3), () {
      _errorMessage = null;
      _isScanLocked = false; // Buka kunci kamera lagi
      notifyListeners();
    });
  }

  void resetForRescan() {
    _errorMessage = null;
    _successMessage = null;
    _lastResult = null;
    _lastScannedCode = null;
    _isScanLocked = false;
    notifyListeners();
  }
}