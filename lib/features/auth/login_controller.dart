import 'package:flutter/foundation.dart';

import 'auth_service.dart';

class LoginController extends ChangeNotifier {
  LoginController({required AuthService authService}) : _authService = authService;

  final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login({required String nis, required String password}) async {
    final String trimmedNis = nis.trim();

    if (trimmedNis.isEmpty) {
      _errorMessage = 'NIS tidak boleh kosong';
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _errorMessage = 'Password minimal 6 karakter';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      await _authService.login(nis: trimmedNis, password: password);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      final String errorMsg = 'Terjadi kesalahan: ${e.toString()}';
      _errorMessage = errorMsg;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}




