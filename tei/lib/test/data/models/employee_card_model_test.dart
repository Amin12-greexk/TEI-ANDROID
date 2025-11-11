import 'dart:convert';
import 'package.flutter_test/flutter_test.dart';
import 'package:tei_app/data/models/employee_card_model.dart';

// Mock JSON data yang diterima dari API
const String mockJsonResponse = '''
{
    "name": "Rangga Setiawan",
    "nik": "10203040",
    "department": "IT Development",
    "position": "Senior Flutter Developer",
    "level": "Staff",
    "status": "Full-Time",
    "joined_at": "2022-01-15T09:00:00.000000Z",
    "card_svg_url": "https://api.example.com/cards/1234.svg",
    "selfie": "https://api.example.com/avatars/1234.png"
}
''';

void main() {
  group('EmployeeCard Model Test', () {
    test('Harus berhasil parsing JSON ke EmployeeCard', () {
      // Arrange
      final Map<String, dynamic> jsonMap = json.decode(mockJsonResponse);
      
      // Act
      final card = EmployeeCard.fromJson(jsonMap);
      
      // Assert
      expect(card.name, "Rangga Setiawan");
      expect(card.nik, "10203040");
      expect(card.department, "IT Development");
      expect(card.position, "Senior Flutter Developer");
      expect(card.level, "Staff");
      expect(card.status, "Full-Time");
      expect(card.joinedAt, DateTime.parse("2022-01-15T09:00:00Z"));
      expect(card.cardSvgUrl, "https://api.example.com/cards/1234.svg");
      expect(card.selfie, "https://api.example.com/avatars/1234.png");
    });

    test('Harus berhasil parsing jika selfie null', () {
      // Arrange
      final jsonMap = json.decode(mockJsonResponse);
      jsonMap.remove('selfie'); // Hapus key selfie
      
      // Act
      final card = EmployeeCard.fromJson(jsonMap);
      
      // Assert
      expect(card.name, "Rangga Setiawan");
      expect(card.selfie, isNull);
    });
  });
}