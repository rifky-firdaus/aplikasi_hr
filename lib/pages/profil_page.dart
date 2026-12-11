// Author: Rifky Firdaus
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/foto_profil_uploader.dart';
import '../widgets/watermark_banner.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  Future<void> _editNama(BuildContext context, String namaLama) async {
    final c = TextEditingController(text: namaLama);
    final namaBaru = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Nama'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (namaBaru == null || namaBaru.isEmpty) return;
    try {
      await AuthService().updateNama(namaBaru);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui nama: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      bottomNavigationBar: const WatermarkBanner(),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, authSnap) {
          final user = authSnap.data;
          if (user == null) return const SizedBox.shrink();

          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: AuthService().profilStream(user.uid),
            builder: (context, profilSnap) {
              final nama = profilSnap.data?.data()?['nama'] as String?;

              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  FotoProfilUploader(user: user),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(nama ?? user.displayName ?? '-'),
                    subtitle: const Text('Nama'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () =>
                          _editNama(context, nama ?? user.displayName ?? ''),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: Text(user.email ?? '-'),
                    subtitle: Text(
                      user.emailVerified
                          ? 'Terverifikasi'
                          : 'Belum terverifikasi',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.login),
                    title: Text(
                      user.providerData.map((p) => p.providerId).join(', '),
                    ),
                    subtitle: const Text('Metode login'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
