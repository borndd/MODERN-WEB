import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/models/user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final controller = AuthController(ref.read(authRepositoryProvider));
  controller.bootstrap();
  return controller;
});

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthController(this._repo) : super(const AuthInitial());

  Future<void> bootstrap() async {
    state = const AuthLoading();
    try {
      final user = await _repo.me();
      state = user == null ? const AuthUnauthenticated() : Authenticated(user);
    } catch (_) {
      state = const AuthUnauthenticated();
    }
  }

  Future<String?> login({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      final user = await _repo.login(email: email, password: password);
      state = Authenticated(user);
      return null;
    } on DioException catch (e) {
      state = const AuthUnauthenticated();
      return _extractError(e);
    } catch (_) {
      state = const AuthUnauthenticated();
      return 'Не удалось войти, попробуйте ещё раз';
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthUnauthenticated();
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final list in errors.values) {
          if (list is List && list.isNotEmpty) return list.first.toString();
        }
      }
      if (data['message'] is String) return data['message'] as String;
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Нет связи с сервером. Проверь подключение.';
    }
    return 'Ошибка ${e.response?.statusCode ?? ''}';
  }
}
