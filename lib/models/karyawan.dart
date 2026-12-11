// Author: Rifky Firdaus
import 'package:cloud_firestore/cloud_firestore.dart';

const daftarDivisi = ['Engineering', 'Finance', 'HR', 'Marketing', 'Sales'];

class Karyawan {
  const Karyawan({
    required this.nik,
    required this.nama,
    required this.divisi,
    required this.gajiPokok,
    required this.aktif,
    required this.tanggalMasuk,
    required this.skills,
  });

  final String nik;
  final String nama;
  final String divisi;
  final int gajiPokok;
  final bool aktif;
  final DateTime tanggalMasuk;
  final List<String> skills;

  factory Karyawan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Karyawan(
      nik: doc.id,
      nama: d['nama'] as String,
      divisi: d['divisi'] as String,
      gajiPokok: (d['gajiPokok'] as num).toInt(),
      aktif: d['aktif'] as bool? ?? true,
      tanggalMasuk: (d['tanggalMasuk'] as Timestamp).toDate(),
      skills: List<String>.from(d['skills'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() => {
        'nik': nik,
        'nama': nama,
        'namaLower': nama.toLowerCase(),
        'divisi': divisi,
        'gajiPokok': gajiPokok,
        'aktif': aktif,
        'tanggalMasuk': Timestamp.fromDate(tanggalMasuk),
        'skills': skills,
      };
}