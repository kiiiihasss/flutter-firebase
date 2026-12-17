import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman verifikasi email sebelum pengguna diizinkan masuk ke halaman utama.
class VerifyEmailPage extends StatefulWidget {
  /// Membuat [VerifyEmailPage] untuk [user] yang belum memverifikasi emailnya.
  const VerifyEmailPage({
    super.key,
    required this.user,
    this.authService,
    this.sessionStorage,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service autentikasi Firebase.
  final AuthService? authService;

  /// Service penyimpanan preferensi sesi lokal.
  final SessionStorageService? sessionStorage;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final AuthService _authService;
  late final SessionStorageService _sessionStorage;
  bool _isChecking = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _sessionStorage = widget.sessionStorage ?? SessionStorageService();
  }

  /// Menyegarkan profil user dari Firebase untuk mengecek apakah email sudah diverifikasi.
  Future<void> _checkVerification() async {
    setState(() => _isChecking = true);
    try {
      final updatedUser = await _authService.reloadCurrentUser();
      if (!mounted) return;
      if (updatedUser == null || !updatedUser.emailVerified) {
        _showSnackBar(
          'Email belum terverifikasi. Silakan cek inbox atau folder spam Anda.',
          isError: true,
        );
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  /// Mengirim ulang tautan verifikasi ke email pengguna.
  Future<void> _resendVerification() async {
    setState(() => _isResending = true);
    try {
      await _authService.sendEmailVerification();
      _showSnackBar('Email verifikasi berhasil dikirim ulang.');
    } on AuthException catch (e) {
      _showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  /// Mengeluarkan pengguna dan membersihkan sesi lokal agar dapat login dengan akun lain.
  Future<void> _signOut() async {
    await _sessionStorage.clearSessionOnSignOut();
    await _authService.signOut();
  }

  /// Menampilkan notifikasi singkat pada SnackBar.
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Email'),
        actions: [
          IconButton(
            onPressed: _signOut,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Verifikasi Email Anda',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kami telah mengirim tautan verifikasi ke:\n${widget.user.email ?? '-'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isChecking ? null : _checkVerification,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _isChecking
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: const Text('Saya Sudah Verifikasi'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isResending ? null : _resendVerification,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.send_outlined),
                    label: Text(
                      _isResending ? 'Mengirim...' : 'Kirim Ulang Email',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _signOut,
                    child: const Text('Keluar / Ganti Akun'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
