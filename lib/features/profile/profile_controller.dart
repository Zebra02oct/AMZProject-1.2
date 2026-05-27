import 'package:flutter/material.dart';
import 'profile_service.dart';

class ProfileController extends ChangeNotifier {
  ProfileController({required ProfileService profileService}) : _profileService = profileService;

  final ProfileService _profileService;

  UserProfileData? _userData;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isChangingPassword = false;

  UserProfileData? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isChangingPassword => _isChangingPassword;

  Future<void> loadUserProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userData = await _profileService.fetchUserProfile();
    } on ProfileException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _isChangingPassword = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Lempar validasi lokal sebagai Exception agar alurnya terpusat di Catch
      if (oldPassword.isEmpty) throw ProfileException('Password lama tidak boleh kosong.');
      if (newPassword.isEmpty) throw ProfileException('Password baru tidak boleh kosong.');
      if (newPassword.length < 6) throw ProfileException('Password minimal 6 karakter.');

      await _profileService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      _errorMessage = null;
      return true;

    } on ProfileException catch (e) {
      _errorMessage = e.message;
      return false;

    } catch (e) {
      _errorMessage = 'Terjadi kesalahan sistem: ${e.toString()}';
      return false;

    } finally {
      _isChangingPassword = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _profileService.logout();
    } catch (e) {
      // Tetap lanjutkan proses logout lokal meskipun API gagal
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}