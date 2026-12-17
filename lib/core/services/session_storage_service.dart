import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan preferensi sesi login secara lokal menggunakan [SharedPreferences].
class SessionStorageService {
  /// Membuat instance [SessionStorageService], dengan [preferences] opsional untuk pengujian.
  SessionStorageService({this.preferences});

  // Kunci penyimpanan pada SharedPreferences.
  static const String _saveLoginKey = 'save_login';
  static const String _savedEmailKey = 'saved_email';
  static const String _isLoggedInKey = 'is_logged_in';

  /// Instance [SharedPreferences] yang dapat di-inject (misalnya saat unit test).
  SharedPreferences? preferences;

  // Mengambil instance SharedPreferences secara lazy agar aman sebelum inisialisasi.
  Future<SharedPreferences> get _prefs async {
    return preferences ??= await SharedPreferences.getInstance();
  }

  /// Mengembalikan `true` jika pengguna mengaktifkan opsi "Simpan login".
  Future<bool> isSaveLoginEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_saveLoginKey) ?? false;
  }

  /// Mengembalikan email tersimpan apabila fitur "Simpan login" aktif, atau `null` jika tidak.
  Future<String?> getSavedEmail() async {
    final prefs = await _prefs;
    if (!(prefs.getBool(_saveLoginKey) ?? false)) {
      return null;
    }
    return prefs.getString(_savedEmailKey);
  }

  /// Mengembalikan status apakah sesi login lokal sedang aktif.
  Future<bool> isLoggedIn() async {
    final prefs = await _prefs;
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Menyimpan status sesi login dan [email] apabila [saveLogin] bernilai `true`.
  Future<void> saveLoginSession({
    required String email,
    required bool saveLogin,
  }) async {
    final prefs = await _prefs;
    await prefs.setBool(_saveLoginKey, saveLogin);
    await prefs.setBool(_isLoggedInKey, true);

    if (saveLogin) {
      await prefs.setString(_savedEmailKey, email.trim());
    } else {
      await prefs.remove(_savedEmailKey);
    }
  }

  /// Membersihkan status login saat keluar, namun tetap mempertahankan email jika "Simpan login" aktif.
  Future<void> clearSessionOnSignOut() async {
    final prefs = await _prefs;
    await prefs.setBool(_isLoggedInKey, false);
    if (!(prefs.getBool(_saveLoginKey) ?? false)) {
      await prefs.remove(_savedEmailKey);
    }
  }
}
