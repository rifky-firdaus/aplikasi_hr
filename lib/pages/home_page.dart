// Author: Rifky Firdaus
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../widgets/watermark_banner.dart';
import 'dokumen_page.dart';
import 'fcm_page.dart';
import 'karyawan/direktori_page.dart';
import 'profil_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = <(IconData, String, Widget)>[
      (Icons.person, 'Profil Saya', const ProfilPage()),
      (Icons.groups, 'Direktori Karyawan', const DirektoriPage()),
      (Icons.folder_open, 'Dokumen Saya', const DokumenPage()),
      (Icons.notifications, 'Notifikasi FCM', const FcmPage()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi HR • Rifky Firdaus'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => _keluar(context),
          ),
        ],
      ),
      bottomNavigationBar: const WatermarkBanner(),
      body: ListView(
        children: [
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.userChanges(),
            builder: (context, authSnap) {
              final user = authSnap.data;
              if (user == null) return const SizedBox.shrink();

              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: AuthService().profilStream(user.uid),
                builder: (context, profilSnap) {
                  final nama = profilSnap.data?.data()?['nama'] as String?;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: user.photoURL != null
                          ? NetworkImage(user.photoURL!)
                          : null,
                      child: user.photoURL == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text('Halo, ${nama ?? user.displayName ?? '-'}'),
                    subtitle: Text(user.email ?? ''),
                  );
                },
              );
            },
          ),
          const Divider(),
          for (final (ikon, judul, halaman) in menu)
            ListTile(
              leading: Icon(ikon),
              title: Text(judul),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => halaman),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    try {
      await FcmService.instance.logout();
    } catch (error, stackTrace) {
      debugPrint('Gagal membersihkan notifikasi saat logout: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    try {
      await AuthService().keluar();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
