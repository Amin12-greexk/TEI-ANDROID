import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tei_scanner/core/providers.dart';
import 'package:tei_scanner/data/models/employee_card_model.dart';
import 'package:vibration/vibration.dart';

/// State:
/// - AsyncValue.data(null): Idle/State awal
/// - AsyncValue.loading(): Sedang memanggil API
/// - AsyncValue.data(EmployeeCard): Sukses, data kartu diterima
/// - AsyncValue.error(error): Gagal, error (401, 404, dll)
final scanViewModelProvider =
    AutoDisposeAsyncNotifierProvider<ScanViewModel, EmployeeCard?>(
  ScanViewModel.new,
);

class ScanViewModel extends AutoDisposeAsyncNotifier<EmployeeCard?> {
  // Flag untuk throttling
  bool _isScanning = false;

  @override
  FutureOr<EmployeeCard?> build() {
    return null; // State awal, tidak ada data
  }

  /// Dipanggil saat QR code terdeteksi oleh MobileScanner
  Future<void> onQrCodeDetected(String rawUrl) async {
    // 1. Throttling: Abaikan jika sedang memproses scan sebelumnya
    if (_isScanning) {
      return;
    }

    try {
      _isScanning = true;
      state = const AsyncValue.loading(); // Set state ke loading

      // 2. Ambil data dari repository
      final repo = ref.read(idCardRepositoryProvider);
      final card = await repo.getCardDetails(rawUrl);

      // 3. Sukses: Set state dengan data kartu
      state = AsyncValue.data(card);

      // 4. Berikan Haptic Feedback
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100);
      }
    } catch (e, s) {
      // 5. Gagal: Set state dengan error (akan ditangkap listener di UI)
      state = AsyncValue.error(e, s);
    } finally {
      // 6. Throttling 1.5 detik
      // Gunakan Timer agar tidak memblokir thread
      Timer(const Duration(milliseconds: 1500), () {
        _isScanning = false;
        
        // 7. Reset state kembali ke idle (data: null)
        // Ini penting agar UI bisa mendeteksi scan berikutnya
        // dan listener `ref.listen` bisa ter-trigger lagi.
        if (state.hasError || state.hasValue) {
           state = const AsyncValue.data(null);
        }
      });
    }
  }
}