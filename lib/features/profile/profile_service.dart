import 'package:dio/dio.dart';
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
    Map<String, dynamic>? asMap(dynamic v) {
      if (v is Map<String, dynamic>) return v;
      if (v is Map) return v.map((k, value) => MapEntry(k.toString(), value));
      return null;
    }

    final Map<String, dynamic> siswaData =
        asMap(json['siswa_data']) ?? asMap(json['siswa']) ?? asMap(json['siswaData']) ?? <String, dynamic>{};

    String pickString(List<dynamic> keys, Map<String, dynamic> source, [Map<String, dynamic>? fallback]) {
      final normalizedKeys = keys.map((k) => k.toString().toLowerCase()).toList();

      dynamic from(Map<String, dynamic> input) {
        final normalizedInput = <String, dynamic>{};
        for (final entry in input.entries) {
          normalizedInput[entry.key.toString().toLowerCase()] = entry.value;
        }

        for (final key in normalizedKeys) {
          final val = normalizedInput[key];
          if (val != null && val.toString().trim().isNotEmpty) return val;
        }
        return null;
      }

      final sourceValue = from(source);
      if (sourceValue != null) return sourceValue.toString();

      if (fallback != null) {
        final fallbackValue = from(fallback);
        if (fallbackValue != null) return fallbackValue.toString();
      }
      return '-';
    }

    final nis = pickString(['nis', 'nisn', 'no_induk', 'nis_siswa'], siswaData, json);
    final phone = pickString(['phone', 'telepon', 'no_telp', 'hp'], siswaData, json);
    final address = pickString(['address', 'alamat'], siswaData, json);

    String kelasStr = '-';
    if (siswaData.containsKey('nama_kelas') && siswaData['nama_kelas'] != null) {
      kelasStr = siswaData['nama_kelas'].toString();
    } else if (siswaData.containsKey('kelas') && siswaData['kelas'] != null) {
      final kelasObj = asMap(siswaData['kelas']);
      if (kelasObj != null) {
        kelasStr = (kelasObj['nama_kelas'] ?? kelasObj['name'] ?? kelasObj['nama'] ?? '').toString();
        if (kelasStr.isEmpty && kelasObj['id'] != null) kelasStr = kelasObj['id'].toString();
      } else {
        kelasStr = siswaData['kelas'].toString();
      }
    } else if (siswaData['kelas_id'] != null) {
      kelasStr = siswaData['kelas_id'].toString();
    } else if (json['kelas_id'] != null) {
      kelasStr = json['kelas_id'].toString();
    }

    return UserProfileData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Siswa',
      email: json['email'] as String? ?? '-',
      nis: nis,
      phone: phone,
      address: address,
      kelas: kelasStr.isNotEmpty ? kelasStr : '-',
    );
  }
}

class ProfileService {
  ProfileService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((dynamic key, dynamic v) => MapEntry(key.toString(), v));
    }
    return <String, dynamic>{};
  }

  Future<dynamic> _getWithFallback(List<String> paths) async {
    Object? lastError;

    for (final String path in paths) {
      try {
        return await _apiService.get(path);
      } catch (e) {
        lastError = e;
      }
    }

    if (lastError is Exception) throw lastError;
    throw ProfileException('Gagal mengambil data profile');
  }

  Future<UserProfileData> fetchUserProfile() async {
    try {
      final dynamic response = await _getWithFallback(<String>['/profile', '/auth/me', '/me']);

      final Map<String, dynamic> responseMap = _asMap(response);
      if (responseMap.isEmpty) {
        throw ProfileException('Response format tidak sesuai');
      }

      final Map<String, dynamic> responseData = _asMap(responseMap['data']);
      final Map<String, dynamic> data = _asMap(responseMap['profile']).isNotEmpty
          ? _asMap(responseMap['profile'])
          : (_asMap(responseData['profile']).isNotEmpty
              ? _asMap(responseData['profile'])
              : (_asMap(responseMap['user']).isNotEmpty
                  ? _asMap(responseMap['user'])
                  : (_asMap(responseData['user']).isNotEmpty ? _asMap(responseData['user']) : responseData)));

      if (data.isEmpty) {
        throw ProfileException('Data profile tidak ditemukan');
      }

      final profile = UserProfileData.fromJson(data);
      return profile;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ProfileException('Tidak dapat terhubung ke server');
      }

      if (e.response?.statusCode == 401) {
        throw ProfileException('Sesi Anda berakhir, silakan login kembali');
      }

      if (e.response?.statusCode == 403) {
        throw ProfileException('Anda tidak memiliki akses ke profile');
      }

      if (e.response?.statusCode == 404) {
        throw ProfileException('Endpoint profile tidak ditemukan di server');
      }

      final backendMessage = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ProfileException(backendMessage?.toString() ?? 'Gagal mengambil data profile');
    } catch (e) {
      if (e is ProfileException) rethrow;
      throw ProfileException('Gagal mengambil data profile');
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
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
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw ProfileException('Password lama yang Anda masukkan salah.');
      }
      if (e.response?.statusCode == 422) {
        final msg = e.response?.data?['message'];
        throw ProfileException(msg?.toString() ?? 'Validasi input gagal.');
      }

      throw ProfileException('Gagal mengubah password. Silakan coba lagi.');
    } catch (e) {
      throw ProfileException('Terjadi kesalahan sistem atau koneksi.');
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/logout', data: {});
    } catch (e) {
      // Tetap lanjutkan proses logout lokal meskipun API gagal
    }
  }
}