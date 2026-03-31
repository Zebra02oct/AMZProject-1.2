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
      debugPrint('✅ [ProfileController] User profile loaded');
    } on ProfileException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ [ProfileController] Error: ${e.message}');
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('❌ [ProfileController] Error: $e');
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
      if (oldPassword.isEmpty) {
        _errorMessage = 'Password lama tidak boleh kosong';
        notifyListeners();
        return false;
      }

      if (newPassword.isEmpty) {
        _errorMessage = 'Password baru tidak boleh kosong';
        notifyListeners();
        return false;
      }

      if (newPassword.length < 6) {
        _errorMessage = 'Password minimal 6 karakter';
        notifyListeners();
        return false;
      }

      await _profileService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      _errorMessage = null;
      debugPrint('✅ [ProfileController] Password changed successfully');
      return true;
    } on ProfileException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ [ProfileController] Error: ${e.message}');
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('❌ [ProfileController] Error: $e');
      return false;
    } finally {
      _isChangingPassword = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _profileService.logout();
      debugPrint('✅ [ProfileController] Logout successful');
    } catch (e) {
      debugPrint('❌ [ProfileController] Logout error: $e');
      // Continue logout even if error
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

