// Author: Rifky Firdaus
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';
import '../../utils/format.dart';
import '../../widgets/watermark_banner.dart';
import 'form_karyawan_page.dart';

class DetailKaryawanPage extends StatefulWidget {
  const DetailKaryawanPage({super.key, required this.nik});
  final String nik;

  @override
  State<DetailKaryawanPage> createState() => _DetailKaryawanPageState();
}

class _DetailKaryawanPageState extends State<DetailKaryawanPage> {
  final _service = KaryawanService();
  late final _stream = _service.streamSatu(widget.nik);
  late final _log = _service.streamLog(widget.nik);

  Future<void> _ubahStatus(Karyawan k) async {
    final arsip = k.aktif;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(arsip ? 'Arsipkan karyawan?' : 'Pulihkan karyawan?'),
        content: Text(arsip
            ? '${k.nama} dipindah ke Arsip. Data tidak dihapus.'
            : '${k.nama} dikembalikan ke direktori.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(arsip ? 'Arsipkan' : 'Pulihkan'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await (arsip ? _service.arsipkan(k) : _service.pulihkan(k));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Karyawan?>(
      stream: _stream,
      builder: (context, snap) {
        final k = snap.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.nik),
            actions: [
              if (k != null)
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormKaryawanPage(karyawan: k),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: const WatermarkBanner(),
          body: k == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _info('Nama', k.nama),
                    _info('Divisi', k.divisi),
                    _info('Gaji pokok', formatRupiah(k.gajiPokok)),
                    _info('Tanggal masuk', formatTanggal(k.tanggalMasuk)),
                    _info('Status', k.aktif ? 'Aktif' : 'Diarsipkan'),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final s in k.skills) Chip(label: Text(s)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _ubahStatus(k),
                      icon: Icon(k.aktif
                          ? Icons.archive_outlined
                          : Icons.unarchive_outlined),
                      label: Text(k.aktif ? 'Arsipkan' : 'Pulihkan'),
                    ),
                    const Divider(height: 32),
                    const Text(
                      'Log Aktivitas',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    _daftarLog(),
                  ],
                ),
        );
      },
    );
  }

  Widget _info(String label, String nilai) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(nilai),
        subtitle: Text(label),
      );

  Widget _daftarLog() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _log,
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        return Column(
          children: [
            for (final doc in snap.data!.docs)
              Builder(builder: (context) {
                final d = doc.data();
                final waktu = (d['waktu'] as Timestamp?)?.toDate();
                final ubah = (d['perubahan'] as Map?)?.keys.join(', ');
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.history),
                  title: Text('${d['aksi']} oleh ${d['olehNama']}'),
                  subtitle: Text([
                    if (waktu != null) formatTanggal(waktu),
                    if (ubah != null && ubah.isNotEmpty) 'field: $ubah',
                  ].join(' • ')),
                );
              }),
          ],
        );
      },
    );
  }
}