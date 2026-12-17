import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/features/auth/presentation/pages/login_page.dart';
import 'package:auth/features/auth/presentation/pages/verify_email_page.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:auth/features/home/presentation/pages/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Gerbang utama autentikasi yang mengarahkan pengguna ke halaman sesuai statusnya.
///
/// Alur routing:
/// 1. Belum login -> [LoginPage]
/// 2. Sudah login tapi belum verifikasi email -> [VerifyEmailPage]
/// 3. Sudah login dan terverifikasi -> [HomePage]
class AuthGate extends StatelessWidget {
  /// Membuat [AuthGate] dengan dependensi opsional untuk kebutuhan pengujian.
  const AuthGate({
    super.key,
    this.authService,
    this.sessionStorage,
  });

  /// Service autentikasi Firebase.
  final AuthService? authService;

  /// Service penyimpanan preferensi sesi lokal.
  final SessionStorageService? sessionStorage;

  @override
  Widget build(BuildContext context) {
    final service = authService ?? AuthService();
    final storage = sessionStorage ?? SessionStorageService();

    // Menggunakan userChanges agar perubahan emailVerified setelah reload() langsung terdeteksi.
    return StreamBuilder<User?>(
      stream: service.userChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginPage(
            authService: service,
            sessionStorage: storage,
          );
        }

        // Tahan pengguna di halaman verifikasi sampai email terkonfirmasi.
        if (!user.emailVerified) {
          return VerifyEmailPage(
            user: user,
            authService: service,
            sessionStorage: storage,
          );
        }

        return HomePage(user: user, authService: service);
      },
    );
  }
}
