import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api_client.dart';
import '../../data/secure_storage.dart';
import '../library/library_controller.dart';

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncValue<void>.data(null));

  final Ref _ref;

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncValue<void>.loading();
    try {
      final Response> res = await _ref
          .read(apiClientProvider)
          .dio
          .post>(
            '/auth/login',
            data: <String, dynamic>{'email': email, 'password': password},
          );
      final String? token = res.data?['token']?.toString();
      if (token == null || token.isEmpty) {
        throw StateError('Token tidak diterima dari server');
      }
      await _ref.read(secureStorageProvider).saveToken(token);
      _ref.invalidate(authTokenProvider);
      _ref.invalidate(bookmarksProvider);
      _ref.invalidate(historyProvider);
      state = const AsyncValue<void>.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue<void>.error(e, st);
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String username,
    required String password,
  }) async {
    state = const AsyncValue<void>.loading();
    try {
      final Response> res = await _ref
          .read(apiClientProvider)
          .dio
          .post>(
            '/auth/register',
            data: <String, dynamic>{
              'email': email,
              'username': username,
              'password': password,
            },
          );
      final String? token = res.data?['token']?.toString();
      if (token == null || token.isEmpty) {
        throw StateError('Token tidak diterima dari server');
      }
      await _ref.read(secureStorageProvider).saveToken(token);
      _ref.invalidate(authTokenProvider);
      state = const AsyncValue<void>.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue<void>.error(e, st);
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(secureStorageProvider).clearToken();
    _ref.invalidate(authTokenProvider);
    _ref.invalidate(bookmarksProvider);
    _ref.invalidate(historyProvider);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>(
  (Ref ref) => AuthController(ref),
);
