// Author: Rifky Firdaus
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/karyawan.dart';

class KaryawanException implements Exception {
  const KaryawanException(this.pesan);
  final String pesan;

  @override
  String toString() => pesan;
}

class KaryawanService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('karyawan');

  DocumentReference<Map<String, dynamic>> get _statistik =>
      _db.collection('statistik').doc('divisi');

  Stream<List<Karyawan>> streamKaryawan({
    required bool aktif,
    String? divisi,
    String cari = '',
  }) {
    Query<Map<String, dynamic>> q = _ref.where('aktif', isEqualTo: aktif);
    if (divisi != null) q = q.where('divisi', isEqualTo: divisi);
    q = q.orderBy('namaLower');

    final kata = cari.trim().toLowerCase();
    if (kata.isNotEmpty) {
      q = q.startAt([kata]).endAt(['$kata\uf8ff']);
    }

    return q.limit(100).snapshots().map(
          (snap) => snap.docs.map(Karyawan.fromDoc).toList(),
        );
  }

  Stream<Karyawan?> streamSatu(String nik) => _ref
      .doc(nik)
      .snapshots()
      .map((d) => d.exists ? Karyawan.fromDoc(d) : null);

  Stream<QuerySnapshot<Map<String, dynamic>>> streamLog(String nik) => _ref
      .doc(nik)
      .collection('log_aktivitas')
      .orderBy('waktu', descending: true)
      .limit(30)
      .snapshots();

  Stream<Map<String, int>> streamStatistik() {
    return _statistik.snapshots().map((doc) {
      final data = doc.data()?['jumlah'] as Map<String, dynamic>? ?? {};
      return data.map((k, v) => MapEntry(k, (v as num).toInt()));
    });
  }

  // CREATE (Transaksi)
  Future<void> tambah(Karyawan k) async {
    final docRef = _ref.doc(k.nik);
    await _db.runTransaction((tx) async {
      final ada = await tx.get(docRef);
      if (ada.exists) {
        throw const KaryawanException('NIK sudah terdaftar');
      }

      tx.set(docRef, {
        ...k.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(_statistik, _deltaDivisi({k.divisi: 1}), SetOptions(merge: true));
      tx.set(docRef.collection('log_aktivitas').doc(), _log('dibuat', {}));
    });
  }

  // UPDATE (Batch Write)
  Future<void> ubah(Karyawan lama, Karyawan baru) async {
    final perubahan = _bandingkan(lama, baru);
    if (perubahan.isEmpty) return;

    final docRef = _ref.doc(lama.nik);
    final batch = _db.batch();

    batch.update(docRef, {
      ...baru.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (lama.divisi != baru.divisi && baru.aktif) {
      batch.set(
        _statistik,
        _deltaDivisi({lama.divisi: -1, baru.divisi: 1}),
        SetOptions(merge: true),
      );
    }

    batch.set(docRef.collection('log_aktivitas').doc(), _log('diubah', perubahan));
    await batch.commit();
  }

  // SOFT DELETE & PULIHKAN (Batch Write)
  Future<void> arsipkan(Karyawan k) => _ubahStatus(k, aktif: false);
  Future<void> pulihkan(Karyawan k) => _ubahStatus(k, aktif: true);

  Future<void> _ubahStatus(Karyawan k, {required bool aktif}) async {
    final docRef = _ref.doc(k.nik);
    final batch = _db.batch()
      ..update(docRef, {
        'aktif': aktif,
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..set(
        _statistik,
        _deltaDivisi({k.divisi: aktif ? 1 : -1}),
        SetOptions(merge: true),
      )
      ..set(
        docRef.collection('log_aktivitas').doc(),
        _log(aktif ? 'dipulihkan' : 'diarsipkan', {}),
      );
    await batch.commit();
  }

  Map<String, dynamic> _deltaDivisi(Map<String, int> delta) => {
        'jumlah': {
          for (final e in delta.entries) e.key: FieldValue.increment(e.value),
        },
      };

  Map<String, dynamic> _log(String aksi, Map<String, dynamic> ubah) {
    final user = FirebaseAuth.instance.currentUser;
    return {
      'aksi': aksi,
      'perubahan': ubah,
      'olehUid': user?.uid,
      'olehNama': '${user?.displayName ?? user?.email} (Rifky Firdaus)',
      'waktu': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> _bandingkan(Karyawan a, Karyawan b) {
    final lama = a.toMap();
    final baru = b.toMap();
    return {
      for (final key in baru.keys)
        if (key != 'namaLower' && '${lama[key]}' != '${baru[key]}')
          key: {'dari': '${lama[key]}', 'ke': '${baru[key]}'},
    };
  }
}