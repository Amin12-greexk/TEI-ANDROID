import 'package:freezed_annotation/freezed_annotation.dart';

part 'employee_card_model.freezed.dart';
part 'employee_card_model.g.dart';

/// Model untuk menampung data ID Card Karyawan.
/// Dibuat immutable menggunakan Freezed.
@freezed
class EmployeeCard with _$EmployeeCard {
  const factory EmployeeCard({
    required String name,
    required String nik,
    required String department,
    required String position,
    required String level,
    required String status,
    
    // Menggunakan JsonKey untuk mapping snake_case dari JSON ke camelCase Dart
    @JsonKey(name: 'joined_at') required DateTime joinedAt,
    @JsonKey(name: 'card_svg_url') required String cardSvgUrl,
    String? selfie, // Avatar (nullable)
  }) = _EmployeeCard;

  /// Factory constructor untuk membuat instance dari JSON.
  factory EmployeeCard.fromJson(Map<String, dynamic> json) =>
      _$EmployeeCardFromJson(json);
}

// CATATAN:
// Jalankan perintah ini di terminal untuk men-generate file .freezed.dart dan .g.dart:
//
// flutter pub run build_runner build --delete-conflicting-outputs
//
// Anda perlu membuat file part '...' di atas secara manual terlebih dahulu
// jika build_runner error tidak menemukannya.