// Author: Rifky Firdaus
import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';
import '../../widgets/watermark_banner.dart';
import 'arsip_page.dart';
import 'detail_karyawan_page.dart';
import 'form_karyawan_page.dart';

class DirektoriPage extends StatefulWidget {
  const DirektoriPage({super.key});

  @override
  State<DirektoriPage> createState() => _DirektoriPageState();
}

class _DirektoriPageState extends State<DirektoriPage> {
  final _service = KaryawanService();
  String? _divisi;
  String _cari = '';
  Timer? _debounce;

  late Stream<List<Karyawan>> _stream = _buatStream();
  late final Stream<Map<String, int>> _statistik = _service.streamStatistik();

  Stream<List<Karyawan>> _buatStream() =>
      _service.streamKaryawan(aktif: true, divisi: _divisi, cari: _cari);

  void _pilihDivisi(String? d) => setState(() {
    _divisi = d;
    _stream = _buatStream();
  });

  void _onCari(String teks) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        _cari = teks;
        _stream = _buatStream();
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _buka(Widget halaman) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Direktori Karyawan'),
        actions: [
          IconButton(
            tooltip: 'Arsip',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => _buka(const ArsipPage()),
          ),
        ],
      ),
      bottomNavigationBar: const WatermarkBanner(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(const FormKaryawanPage()),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              onChanged: _onCari,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari awalan nama, mis. "bud"',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          _filterDivisi(),
          Expanded(child: _daftar()),
        ],
      ),
    );
  }

  Widget _filterDivisi() {
    return StreamBuilder<Map<String, int>>(
      stream: _statistik,
      builder: (context, snap) {
        final jumlah = snap.data ?? const {};
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Semua'),
                selected: _divisi == null,
                onSelected: (_) => _pilihDivisi(null),
              ),
              for (final d in daftarDivisi)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: Text('$d (${jumlah[d] ?? 0})'),
                    selected: _divisi == d,
                    onSelected: (on) => _pilihDivisi(on ? d : null),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _daftar() {
    return StreamBuilder<List<Karyawan>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText('Error: ${snap.error}'),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return const Center(child: Text('Tidak ada karyawan'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: list.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text('${list.length} karyawan ditampilkan'),
              );
            }
            final k = list[i - 1];
            return ListTile(
              leading: CircleAvatar(child: Text(k.nama[0].toUpperCase())),
              title: Text(k.nama),
              subtitle: Text('${k.nik} • ${k.divisi}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _buka(DetailKaryawanPage(nik: k.nik)),
            );
          },
        );
      },
    );
  }
}
