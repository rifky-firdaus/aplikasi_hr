// Author: Rifky Firdaus
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'config.dart';
import 'firebase_options.dart';
import 'pages/auth/auth_wrapper.dart';
import 'services/fcm_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize(); // google_sign_in 7.x
  await siapkanStorage();
  FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);

  runApp(const AplikasiHR());

  unawaited(
    FcmService.instance.init().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      debugPrint('Gagal menginisialisasi FCM: $error');
      debugPrintStack(stackTrace: stackTrace);
    }),
  );
}

class AplikasiHR extends StatelessWidget {
  const AplikasiHR({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi HR - Rifky Firdaus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const AuthWrapper(),
    );
  }
}
