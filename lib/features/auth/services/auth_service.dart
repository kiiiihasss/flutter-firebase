import 'package:auth/core/utils/firebase_auth_error_mapper.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Exception khusus autentikasi yang membawa pesan error ramah pengguna.
class AuthException implements Exception {
  /// Membuat [AuthException] dengan [message] yang siap ditampilkan ke UI.
  AuthException(this.message);

  /// Pesan kesalahan yang telah diterjemahkan.
  final String message;

  @override
  String toString() => message;
}

/// Layanan pembungkus [FirebaseAuth] untuk seluruh alur autentikasi email/password.
class AuthService {
  /// Membuat [AuthService] dengan [firebaseAuth] opsional (memudahkan mocking saat testing).
  AuthService({this.firebaseAuth});

  /// Instance [FirebaseAuth] yang dapat di-inject.
  final FirebaseAuth? firebaseAuth;

  // Menggunakan getter lazy agar FirebaseAuth.instance tidak langsung dipanggil sebelum Firebase.initializeApp().
  FirebaseAuth get _auth => firebaseAuth ?? FirebaseAuth.instance;

  /// Stream perubahan status login (login / logout).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Stream perubahan data user, termasuk setelah pemanggilan `reload()` untuk status verifikasi email.
  Stream<User?> get userChanges => _auth.userChanges();

  /// Mengembalikan pengguna yang sedang login saat ini, atau `null` jika belum login.
  User? get currentUser => _auth.currentUser;

  /// Melakukan login menggunakan [email] dan [password].
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(FirebaseAuthErrorMapper.fromCode(e.code));
    }
  }

  /// Mendaftarkan akun baru menggunakan [email] dan [password], lalu mengirim email verifikasi.
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Kirim tautan verifikasi segera setelah akun berhasil dibuat.
      await credential.user?.sendEmailVerification();
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(FirebaseAuthErrorMapper.fromCode(e.code));
    }
  }

  /// Mengirim ulang tautan verifikasi ke email pengguna yang sedang login.
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw AuthException('Pengguna tidak ditemukan.');
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(FirebaseAuthErrorMapper.fromCode(e.code));
    }
  }

  /// Menyegarkan data pengguna dari server Firebase (misalnya untuk mengecek `emailVerified`).
  Future<User?> reloadCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      return _auth.currentUser;
    } on FirebaseAuthException catch (e) {
      throw AuthException(FirebaseAuthErrorMapper.fromCode(e.code));
    }
  }

  /// Mengirim tautan reset password ke alamat [email].
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(FirebaseAuthErrorMapper.fromCode(e.code));
    }
  }

  /// Mengeluarkan pengguna dari sesi Firebase saat ini.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
