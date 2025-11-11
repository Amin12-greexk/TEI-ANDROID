import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tei_app/core/networking/dio_client.dart';
import 'package:tei_app/data/repositories/id_card_repository.dart';

// -------------------
// Core / Infra
// -------------------

/// Provider untuk instance Dio (HTTP Client)
/// Sudah termasuk interceptor untuk timeout dan retry.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 7),
    receiveTimeout: const Duration(seconds: 7),
  ));
  
  dio.interceptors.add(RetryOnTimeoutInterceptor(dio));
  return dio;
});

/// Provider untuk SharedPreferences (Penyimpanan Lokal)
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

// -------------------
// Data Layer (Repositories)
// -------------------

/// Provider untuk IdCardRepository
/// Menggunakan 'autoDispose' agar state-nya bersih saat tidak digunakan.
final idCardRepositoryProvider = Provider.autoDispose<IdCardRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return IdCardRepository(dio);
});