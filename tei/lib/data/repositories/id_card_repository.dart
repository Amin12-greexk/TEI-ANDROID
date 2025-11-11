import 'package:dio/dio.dart';
import 'package:tei_scanner/data/models/employee_card_model.dart';

/// Exception kustom untuk error yang spesifik pada domain ID Card
class IdCardException implements Exception {
  final String message;
  final int? statusCode;
  IdCardException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class IdCardRepository {
  final Dio _dio;

  IdCardRepository(this._dio);

  /// Mengambil detail ID Card dari FULL SIGNED URL yang didapat dari QR.
  Future<EmployeeCard> getCardDetails(String fullUrl) async {
    try {
      final response = await _dio.get(fullUrl);
      
      // Response 200 OK
      if (response.data != null) {
        return EmployeeCard.fromJson(response.data);
      } else {
        throw IdCardException("Data respons kosong", statusCode: 200);
      }
    } on DioException catch (e) {
      // Tangani error HTTP (4xx, 5xx)
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        switch (statusCode) {
          case 401:
            throw IdCardException("QR kadaluarsa atau tidak valid", statusCode: 401);
          case 410:
            throw IdCardException("ID Card telah dicabut", statusCode: 410);
          case 404:
            throw IdCardException("ID Card tidak ditemukan", statusCode: 404);
          default:
            throw IdCardException("Error server: $statusCode", statusCode: statusCode);
        }
      }
      
      // Tangani error jaringan / timeout
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout) {
        throw IdCardException("Koneksi timeout. Silakan coba lagi.");
      }
      
      throw IdCardException("Gagal terhubung ke server. Periksa koneksi Anda.");
    } catch (e) {
      // Tangani error parsing JSON atau lainnya
      throw IdCardException("Gagal memproses data: ${e.toString()}");
    }
  }
}