// Author: Rifky Firdaus
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FCM background [Rifky Firdaus]: ${message.messageId}');
}

class FcmService {
  FcmService._();
  static final instance = FcmService._();

  static const topik = 'semua_karyawan';

  static const _channel = AndroidNotificationChannel(
    'hr_notifikasi',
    'Notifikasi HR',
    description: 'Notifikasi dari Aplikasi HR - Rifky Firdaus',
    importance: Importance.high,
  );

  final _fcm = FirebaseMessaging.instance;
  final _lokal = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await _fcm.requestPermission();

    await _lokal.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    await _lokal
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // Foreground
    FirebaseMessaging.onMessage.listen(_tampilkan);

    // Background dibuka
    FirebaseMessaging.onMessageOpenedApp.listen(_dibuka);

    // Terminated dibuka
    final awal = await _fcm.getInitialMessage();
    if (awal != null) _dibuka(awal);

    _fcm.onRegistered.listen(_simpanToken);
    await _fcm.register();
    await _fcm.subscribeToTopic(topik);
  }

  Future<void> _simpanToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('fcm_tokens').doc(uid).set({
      'token': token,
      'pemilik': 'Rifky Firdaus',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _tampilkan(RemoteMessage m) {
    final n = m.notification;
    if (n == null) return;

    _lokal.show(
      id: m.hashCode,
      title: n.title,
      body: n.body,
      payload: m.data['tipe'] as String?,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  void _dibuka(RemoteMessage m) {
    debugPrint('Notifikasi dibuka [Rifky Firdaus], data: ${m.data}');
  }

  Future<void> logout() async {
    await _fcm.unsubscribeFromTopic(topik);
    await _fcm.unregister();
  }
}
