import 'package:auth/features/auth/services/auth_service.dart';
import 'package:auth/features/home/presentation/widgets/home_dashboard.dart';
import 'package:auth/features/notes/presentation/pages/note_page.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:auth/features/profile/presentation/pages/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Kerangka utama aplikasi setelah pengguna login dan terverifikasi.
///
/// Menyediakan navigasi bawah ([NavigationBar]) untuk berpindah antara
/// tab Beranda, Catatan, dan Profil sambil menjaga state setiap tab dengan [IndexedStack].
class HomePage extends StatefulWidget {
  /// Membuat [HomePage] untuk pengguna [user].
  const HomePage({
    super.key,
    required this.user,
    this.authService,
    this.noteService,
  });

  /// Data pengguna Firebase yang sedang aktif.
  final User user;

  /// Service autentikasi opsional (untuk diteruskan ke [ProfilePage]).
  final AuthService? authService;

  /// Service catatan Firestore opsional.
  final NoteService? noteService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final NoteService _noteService;

  @override
  void initState() {
    super.initState();
    _noteService = widget.noteService ?? NoteService();
  }

  /// Mengubah tab aktif berdasarkan indeks destinasi yang dipilih.
  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboard(
        user: widget.user,
        noteService: _noteService,
        onNavigateToTab: _onTabSelected,
      ),
      NotePage(
        userId: widget.user.uid,
        noteService: _noteService,
      ),
      ProfilePage(
        user: widget.user,
        authService: widget.authService,
      ),
    ];

    return Scaffold(
      // IndexedStack menjaga state tiap halaman (mis. posisi scroll & pencarian) saat pindah tab.
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
