import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tei_app/core/providers.dart';
import 'package:tei_app/features/auth/application/auth_view_model.dart'; // Import baru

// Provider untuk menyimpan Base Host
final baseHostProvider = StateProvider<String>((ref) => '');

// Provider untuk Info Aplikasi (Versi)
final appInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});

// Provider untuk Info Perangkat
final deviceInfoProvider = FutureProvider<String>((ref) async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  try {
    if (Theme.of(ref.context).platform == TargetPlatform.android) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return '${androidInfo.manufacturer} ${androidInfo.model} (Android ${androidInfo.version.release})';
    } else if (Theme.of(ref.context).platform == TargetPlatform.iOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return '${iosInfo.name} ${iosInfo.model} (iOS ${iosInfo.systemVersion})';
    }
  } catch (e) {
    //
  }
  return 'Unknown Device';
});

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _hostController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Load saved host
    _loadSavedHost();
  }

  Future<void> _loadSavedHost() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final savedHost = prefs.getString('base_host') ?? 'http://192.168.1.10:8000';
    _hostController.text = savedHost;
    ref.read(baseHostProvider.notifier).state = savedHost;
  }

  Future<void> _saveHost() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString('base_host', _hostController.text);
    ref.read(baseHostProvider.notifier).state = _hostController.text;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Host disimpan!')),
      );
    }
  }

  Future<void> _testConnection() async {
    setState(() => _isLoading = true);
    final dio = ref.read(dioProvider);
    final host = _hostController.text;

    try {
      // Asumsi backend punya endpoint /api/health atau semacamnya
      // Ganti '/api/health' jika endpoint-nya berbeda
      await dio.get('$host/api/health'); 
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Koneksi ke $host berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal terhubung ke $host. Periksa URL atau jaringan.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /*
      // AppBar dipindahkan ke MainNavigationPage
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      */
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Koneksi Server',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Atur "Base Host" server backend Anda. Ini HANYA digunakan untuk tombol "Test Connection". Pemindai QR akan menggunakan URL lengkap dari QR.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _hostController,
            decoration: const InputDecoration(
              labelText: 'Base Host URL',
              hintText: 'http://192.168.x.x:8000',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saveHost,
            child: const Text('Simpan Host'),
          ),
          OutlinedButton(
            onPressed: _isLoading ? null : _testConnection,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Test Connection'),
          ),
          
          const Divider(height: 40),
          
          Text(
            'Info Aplikasi',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ref.watch(appInfoProvider).when(
                data: (info) => ListTile(
                  title: const Text('Versi Aplikasi'),
                  subtitle: Text('${info.appName} v${info.version} (${info.buildNumber})'),
                ),
                loading: () => const ListTile(title: Text('Memuat...')),
                error: (e, s) => ListTile(title: Text('Error: $e')),
              ),
        ref.watch(deviceInfoProvider).when(
                data: (info) => ListTile(
                  title: const Text('Perangkat'),
                  subtitle: Text(info),
                ),
                loading: () => const ListTile(title: Text('Memuat...')),
                error: (e, s) => ListTile(title: Text('Error: $e')),
              ),
          
          // --- Tombol Logout Ditambahkan ---
          const Divider(height: 40),
          ListTile(
            leading: Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Logout',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            onTap: () {
              // Panggil fungsi logout dari view model
              ref.read(authViewModelProvider.notifier).logout();
              // AuthGate akan otomatis mengarahkan ke halaman Login
            },
          ),
        ],
      ),
    );
  }
}