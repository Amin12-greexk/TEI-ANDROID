import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder untuk memantau perubahan konektivitas
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snapshot) {
        // Cek jika hasil (snapshot) tidak ada koneksi
        final bool isOffline = snapshot.hasData &&
            snapshot.data != null &&
            !snapshot.data!.contains(ConnectivityResult.mobile) &&
            !snapshot.data!.contains(ConnectivityResult.wifi) &&
            !snapshot.data!.contains(ConnectivityResult.ethernet);

        if (isOffline) {
          // Tampilkan banner jika offline
          return Material(
            child: Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: const Text(
                'Anda sedang offline. Periksa koneksi internet Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          );
        } else {
          // Sembunyikan jika online
          return const SizedBox.shrink();
        }
      },
    );
  }
}