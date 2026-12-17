import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/features/auth/presentation/pages/auth_gate.dart';
import 'package:auth/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Titik masuk utama aplikasi Flutter.
Future<void> main() async {
  // Pastikan binding Flutter siap sebelum memanggil plugin native/asinkron.
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase menggunakan konfigurasi platform dari FlutterFire CLI.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Jika pengguna sebelumnya tidak mencentang "Simpan login",
  // keluarkan sesi Firebase secara otomatis saat aplikasi dibuka ulang.
  final sessionStorage = SessionStorageService();
  final saveLogin = await sessionStorage.isSaveLoginEnabled();
  if (!saveLogin && FirebaseAuth.instance.currentUser != null) {
    await sessionStorage.clearSessionOnSignOut();
    await FirebaseAuth.instance.signOut();
  }

  runApp(const MyApp());
}

/// Widget akar aplikasi dengan konfigurasi tema Material 3 dan [AuthGate].
class MyApp extends StatelessWidget {
  /// Membuat instance [MyApp].
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
