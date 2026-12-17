import 'package:flutter/material.dart';

/// Komponen input teks reusable yang digunakan pada form Login dan Register.
class AuthTextField extends StatelessWidget {
  /// Membuat [AuthTextField] dengan dekorasi outline standar.
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
    this.onFieldSubmitted,
  });

  /// Controller untuk membaca dan mengubah nilai input.
  final TextEditingController controller;

  /// Label yang ditampilkan di atas/dalam kolom input.
  final String label;

  /// Teks petunjuk (placeholder) saat kolom kosong.
  final String hint;

  /// Ikon di sisi kiri kolom input.
  final IconData prefixIcon;

  /// Fungsi validasi input form.
  final String? Function(String?)? validator;

  /// Tipe keyboard (misalnya email atau teks biasa).
  final TextInputType? keyboardType;

  /// Aksi tombol enter pada keyboard (next / done).
  final TextInputAction? textInputAction;

  /// Menyembunyikan karakter input (untuk kolom password).
  final bool obscureText;

  /// Widget opsional di sisi kanan kolom (misalnya tombol lihat password).
  final Widget? suffixIcon;

  /// Callback saat pengguna menekan tombol submit di keyboard.
  final void Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
