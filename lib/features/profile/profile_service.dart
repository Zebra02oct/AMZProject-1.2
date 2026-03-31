import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ProfileException implements Exception {
  ProfileException(this.message);
  final String message;
}

class UserProfileData {
  UserProfileData({
    required this.id,
    required this.name,
    required this.email,
    required this.nis,
    required this.kelas,
    required this.phone,
    required this.address,
  });

  final int id;
  final String name;
  final String email;
  final String nis;
  final String kelas;
  final String phone;
  final String address;

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    final siswaData = json['siswa_data'] as Map<String, dynamic>? ?? {};
    final kelasField = json['kelas'] ?? siswaData['kelas'];
    String kelasValue;

    if (kelasField is Map<String, dynamic>) {
      kelasValue = kelasField['nama']?.toString() ?? kelasField['name']?.toString() ?? '-';
    } else if (kelasField != null) {
      kelasValue = kelasField.toString();
    } else {
      // Fallback ke kelas_id jika backend hanya kirim id
      kelasValue = siswaData['kelas_id']?.toString() ?? '-';
    }

    return UserProfileData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '-',
      email: json['email'] as String? ?? '-',
      nis: siswaData['nis'] as String? ?? '-',
      kelas: kelasValue,
      phone: siswaData['phone'] as String? ?? '-',
      address: siswaData['address'] as String? ?? '-',
    );
  }
}

class ProfileService {
  ProfileService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<UserProfileData> fetchUserProfile() async {
    try {
      debugPrint('🌐 [Profile] Fetching user profile...');
      
      final dynamic response = await _apiService.get('/me');

      if (response is! Map<String, dynamic>) {
        throw ProfileException('Response format tidak sesuai');
      }

      final data = response['user'] as Map<String, dynamic>?;
      if (data == null) {
        throw ProfileException('Data profile tidak ditemukan');
      }

      final profile = UserProfileData.fromJson(data);
      debugPrint('📦 [Profile] Profile loaded: ${profile.name}');
      return profile;
    } catch (e) {
      debugPrint('❌ [Profile] Error: $e');
      throw ProfileException('Gagal mengambil data profile');
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      debugPrint('🌐 [Profile] Changing password...');

      if (newPassword.length < 6) {
        throw ProfileException('Password minimal 6 karakter');
      }

      await _apiService.post(
        '/change-password',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPassword,
        },
      );

      debugPrint('✅ [Profile] Password changed successfully');
    } catch (e) {
      debugPrint('❌ [Profile] Error: $e');
      if (e.toString().contains('401')) {
        throw ProfileException('Password lama tidak sesuai');
      }
      throw ProfileException('Gagal mengubah password');
    }
  }

  Future<void> logout() async {
    try {
      debugPrint('🌐 [Profile] Logging out...');
      
      await _apiService.post('/logout', data: {});
      
      debugPrint('✅ [Profile] Logout successful');
    } catch (e) {
      debugPrint('❌ [Profile] Error: $e');
      // Continue logout even if API fails
    }
  }
}

