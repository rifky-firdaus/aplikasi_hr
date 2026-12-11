// Author: Rifky Firdaus
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// true = Storage Emulator lokal, false = Firebase cloud
const pakaiStorageEmulator = true;

/// 'localhost' untuk Emulator Android; isi IP laptop jika memakai HP fisik
const hostEmulator = '192.168.0.101';

FirebaseStorage storageInstance() {
  if (!pakaiStorageEmulator) return FirebaseStorage.instance;
  final projectId = Firebase.app().options.projectId;
  return FirebaseStorage.instanceFor(bucket: '$projectId.firebasestorage.app');
}

Future<void> siapkanStorage() async {
  if (pakaiStorageEmulator) {
    await storageInstance().useStorageEmulator(hostEmulator, 9199);
  }
}
