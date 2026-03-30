import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../services/location_service.dart';
import 'scan_service.dart';

class ScanController extends ChangeNotifier {
  ScanController({required ScanService scanService})
    : _scanService = scanService;

  final ScanService _scanService;

  bool _isSubmitting = false;
  bool _isCameraDenied = false;
  bool _isScanLocked = false;
  bool _isLocationReady = false;
  String? _errorMessage;
  String? _lastScannedCode;
  ScanAttendanceResult? _lastResult;

  bool get isSubmitting => _isSubmitting;
  bool get isCameraDenied => _isCameraDenied;
  bool get isLocationReady => _isLocationReady;
  String? get errorMessage => _errorMessage;
  String? get lastScannedCode => _lastScannedCode;
  ScanAttendanceResult? get lastResult => _lastResult;

  Future<void> checkLocationStatus() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    final LocationPermission permission = await Geolocator.checkPermission();
    _isLocationReady =
        serviceEnabled &&
        permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
    notifyListeners();
  }

  void setCameraDenied(bool value) {
    if (_isCameraDenied == value) {
      return;
    }

    _isCameraDenied = value;
    notifyListeners();
  }

  Future<bool> processScan(String? qrValue) async {
    if (_isSubmitting || _isScanLocked) {
      return false;
    }

    final String qrCode = (qrValue ?? '').trim();
    if (qrCode.isEmpty) {
      _errorMessage = 'QR tidak dikenali';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _lastScannedCode = qrCode;
    _isSubmitting = true;
    notifyListeners();

    try {
      final Position? position = await LocationService.getCurrentLocation();
      if (position == null) {
        _errorMessage = 'Aktifkan lokasi untuk melanjutkan';
        _isScanLocked = false;
        return false;
      }

      final ScanAttendanceResult result = await _scanService.submitAttendance(
        qrCode: qrCode,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      );

      _lastResult = result;
      _isScanLocked = true;
      await checkLocationStatus();
      return true;
    } on ScanException catch (e) {
      _errorMessage = e.message;
      _isScanLocked = false;
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan, coba lagi';
      _isScanLocked = false;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void resetForRescan() {
    _errorMessage = null;
    _lastResult = null;
    _lastScannedCode = null;
    _isScanLocked = false;
    notifyListeners();
  }
}
