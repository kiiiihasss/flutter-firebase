/// Penerjemah kode error teknis Firebase Auth menjadi pesan Bahasa Indonesia.
class FirebaseAuthErrorMapper {
  FirebaseAuthErrorMapper._();

  // Peta kode error umum dari Firebase Authentication ke pesan ramah pengguna.
  static const Map<String, String> _messages = {
    'invalid-email': 'Format email tidak valid.',
    'user-disabled': 'Akun ini telah dinonaktifkan.',
    'user-not-found': 'Akun dengan email tersebut tidak ditemukan.',
    'wrong-password': 'Password yang dimasukkan salah.',
    'invalid-credential': 'Email atau password salah.',
    'email-already-in-use': 'Email sudah terdaftar. Silakan login.',
    'operation-not-allowed': 'Login email/password belum diaktifkan di Firebase.',
    'weak-password': 'Password terlalu lemah (minimal 6 karakter).',
    'too-many-requests': 'Terlalu banyak percobaan. Coba lagi nanti.',
    'network-request-failed': 'Koneksi internet bermasalah. Periksa jaringan Anda.',
  };

  /// Mengembalikan pesan error lokal berdasarkan [code] dari `FirebaseAuthException`.
  static String fromCode(String code) {
    return _messages[code] ?? 'Terjadi kesalahan autentikasi ($code).';
  }
}
