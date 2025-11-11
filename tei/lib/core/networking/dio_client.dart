import 'package:dio/dio.dart';

/// Interceptor kustom untuk menangani retry (1x) jika terjadi timeout.
class RetryOnTimeoutInterceptor extends Interceptor {
  final Dio dio;
  
  // Set maksimal 1x retry
  static const int _maxRetries = 1;

  RetryOnTimeoutInterceptor(this.dio);

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    
    // Cek apakah error adalah timeout
    if (_isTimeout(err)) {
      // Ambil jumlah retry dari request 'extra'
      int retryCount = err.requestOptions.extra['retry_count'] ?? 0;
      
      if (retryCount < _maxRetries) {
        // Tambah hitungan retry
        retryCount++;
        err.requestOptions.extra['retry_count'] = retryCount;

        try {
          // Kirim ulang request
          final response = await dio.fetch(err.requestOptions);
          // Jika sukses, selesaikan (resolve) handler
          return handler.resolve(response);
        } catch (e) {
          // Jika retry gagal, teruskan error
          return handler.next(err);
        }
      }
    }
    
    // Jika bukan timeout atau sudah melebihi max retry, teruskan error
    return handler.next(err);
  }

  bool _isTimeout(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout;
  }
}