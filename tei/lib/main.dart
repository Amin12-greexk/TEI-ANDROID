// Copyright 2024. All rights reserved.
    //
    // Dilarang menyalin, menyebarkan, atau memodifikasi kode ini
    // tanpa izin tertulis dari pemilik hak cipta.

    import 'package:flutter/material.dart';
    import 'package:flutter_riverpod/flutter_riverpod.dart';
    import 'package:tei_app/core/theme/app_theme.dart';
    import 'package:tei_app/features/auth/presentation/auth_gate.dart';

    // (Perbarui 'tei_scanner' jika nama proyek Anda berbeda, misal 'tei_app')

    void main() {
      WidgetsFlutterBinding.ensureInitialized();
      // Tambahkan setup lain di sini jika perlu (misal: Firebase, SharedPreferences init)
      runApp(
        const ProviderScope(
          child: TEIApp(),
        ),
      );
    }

    class TEIApp extends ConsumerWidget {
      const TEIApp({super.key});

      @override
      Widget build(BuildContext context, WidgetRef ref) {
        return MaterialApp(
          title: 'TEI', // Diubah dari 'TEI Scanner'
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system, // Gunakan tema sistem (terang/gelap)
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const AuthGate(), // Mulai dari gerbang autentikasi
        );
      }
    }