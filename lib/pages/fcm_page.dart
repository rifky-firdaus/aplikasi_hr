// Author: Rifky Firdaus
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/watermark_banner.dart';

class FcmPage extends StatefulWidget {
  const FcmPage({super.key});

  @override
  State<FcmPage> createState() => _FcmPageState();
}

class _FcmPageState extends State<FcmPage> {
  String? _fcmToken;
  bool _loadingToken = true;

  @override
  void initState() {
    super.initState();
    _ambilToken();
  }

  Future<void> _ambilToken() async {
    setState(() => _loadingToken = true);
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (mounted) {
        setState(() {
          _fcmToken = token;
          _loadingToken = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _fcmToken = 'Gagal mengambil token: $e';
          _loadingToken = false;
        });
      }
    }
  }

  Future<void> _periksaIzin() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (!mounted) return;
    final status = settings.authorizationStatus == AuthorizationStatus.authorized
        ? 'Notifikasi diizinkan'
        : 'Izin notifikasi ditolak (${settings.authorizationStatus.name})';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(status)),
    );
  }

  void _salinToken() {
    if (_fcmToken == null || _fcmToken!.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _fcmToken!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('FCM Token disalin ke clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi FCM'),
      ),
      body: Column(
        children: [
          const WatermarkBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications_active_outlined, size: 72),
                  const SizedBox(height: 16),
                  const Text(
                    'Perangkat berlangganan topik notifikasi karyawan.\nPesan baru akan ditampilkan melalui notifikasi perangkat.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Topik: semua_karyawan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _periksaIzin,
                      child: const Text('Periksa izin notifikasi'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'FCM Device Token (Rifky Firdaus)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                onPressed: _salinToken,
                                icon: const Icon(Icons.copy, size: 20),
                                tooltip: 'Salin Token',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_loadingToken)
                            const Center(child: CircularProgressIndicator())
                          else
                            SelectableText(
                              _fcmToken ?? 'Token tidak tersedia',
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _salinToken,
                              icon: const Icon(Icons.copy, size: 18),
                              label: const Text('Salin FCM Token'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}