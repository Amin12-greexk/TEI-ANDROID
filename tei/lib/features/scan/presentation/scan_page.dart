import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tei_app/features/scan/presentation/scan_view_model.dart';
import 'package:tei_app/features/scan/presentation/widgets/id_card_popup.dart';
import 'package:tei_app/features/scan/presentation/widgets/scanner_overlay.dart';
// import 'package:tei_scanner/features/settings/presentation/settings_page.dart'; // Tidak perlu lagi
import 'package:tei_app/widgets/offline_banner.dart';

class ScanPage extends ConsumerWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal, // Implisit throttling
    );

    // Listener untuk state perubahan dari ViewModel
    ref.listen(scanViewModelProvider, (previous, next) {
      next.when(
        data: (card) {
          if (card != null) {
            // Jika sukses, tampilkan popup
            IdCardPopup.show(context, card);
          }
        },
        error: (error, stack) {
          // Jika error (401, 404, 410, dll), tampilkan SnackBar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString()),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
        loading: () {
          // Opsional: tampilkan loading indicator
          // (mungkin tidak perlu jika sangat cepat)
        },
      );
    });

    return Scaffold(
      /* // AppBar dipindahkan ke MainNavigationPage
      appBar: AppBar(
        title: const Text('TEI Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      */
      body: Stack(
        children: [
          // Tampilan Kamera
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final String? code = capture.barcodes.first.rawValue;
              if (code != null) {
                // Kirim URL hasil scan ke ViewModel
                ref
                    .read(scanViewModelProvider.notifier)
                    .onQrCodeDetected(code);
              }
            },
          ),
          
          // Overlay (Target Bidik)
          const ScannerOverlay(),

          // Banner Offline
          const Align(
            alignment: Alignment.topCenter,
            child: OfflineBanner(),
          ),
        ],
      ),
    );
  }
}