import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:tei_app/data/models/employee_card_model.dart';

class IdCardPopup {
  /// Helper untuk menampilkan modal bottom sheet
  static Future<void> show(BuildContext context, EmployeeCard card) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Izinkan sheet mengambil > 50% tinggi
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8, // Mulai di 80% tinggi
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return IdCardPopupContent(
            card: card,
            scrollController: scrollController,
          );
        },
      ),
    );
  }
}

class IdCardPopupContent extends StatelessWidget {
  final EmployeeCard card;
  final ScrollController scrollController;

  const IdCardPopupContent({
    super.key,
    required this.card,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        controller: scrollController,
        children: [
          // Handle (garis abu-abu di atas)
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar (jika ada)
          if (card.selfie != null && card.selfie!.isNotEmpty)
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(card.selfie!),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Gambar Kartu SVG (lebar ~340)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 340,
              ),
              child: SvgPicture.network(
                card.cardSvgUrl,
                placeholderBuilder: (context) => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Detail Teks
          _buildDetailRow(
            context,
            'Nama',
            card.name,
            style: textTheme.titleLarge,
          ),
          _buildDetailRow(context, 'NIK', card.nik),
          _buildDetailRow(context, 'Departemen', card.department),
          _buildDetailRow(context, 'Posisi', card.position),
          _buildDetailRow(context, 'Level', card.level),
          _buildDetailRow(context, 'Status', card.status),
          _buildDetailRow(
            context,
            'Tanggal Bergabung',
            DateFormat('d MMMM yyyy', 'id_ID').format(card.joinedAt),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value,
      {TextStyle? style}) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: style ?? textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}