import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import 'models/user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.read(dioProvider),
    storage: ref.read(secureStorageProvider),
  );
});

class AuthRepository {
  final Dio dio;
  final SecureStorage storage;

  AuthRepository({required this.dio, required this.storage});

  Future<User> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    final response = await dio.post('/login', data: {
      'email': email,
      'password': password,
      'device_name': deviceName,
    });

    final token = response.data['token'] as String;
    await storage.writeToken(token);
    return User.fromJson(Map<String, dynamic>.from(response.data['user']));
  }

  Future<User?> me() async {
    final token = await storage.readToken();
    if (token == null) return null;
    try {
      final response = await dio.get('/me');
      return User.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await dio.post('/logout');
    } catch (_) {
      // ignore network errors on logout — we still clear local state
    }
    await storage.clear();
  }
}
