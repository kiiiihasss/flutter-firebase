import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman beranda yang menampilkan sapaan pengguna, ringkasan catatan, dan pintasan navigasi.
class HomeDashboard extends StatelessWidget {
  /// Membuat [HomeDashboard] untuk [user] dengan [noteService] dan callback [onNavigateToTab].
  const HomeDashboard({
    super.key,
    required this.user,
    required this.noteService,
    required this.onNavigateToTab,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service Firestore untuk membaca jumlah catatan secara real-time.
  final NoteService noteService;

  /// Callback untuk berpindah tab pada [NavigationBar] di `HomePage`.
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = user.displayName?.trim();
    final greetingName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (user.email ?? 'Pengguna');

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Halo, $greetingName',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Selamat datang di aplikasi Anda.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          // Kartu ringkasan jumlah catatan yang tersinkronisasi real-time dari Firestore.
          StreamBuilder<List<NoteItem>>(
            stream: noteService.watchNotes(user.uid),
            builder: (context, snapshot) {
              final count = snapshot.data?.length ?? 0;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.note_alt_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: const Text('Total Catatan'),
                  subtitle: Text('$count catatan tersimpan di Firestore'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onNavigateToTab(1),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Kartu pintasan menuju tab Profil Akun.
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Icon(
                  Icons.person_outline,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
              title: const Text('Profil Akun'),
              subtitle: Text(user.email ?? 'Lihat detail akun'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onNavigateToTab(2),
            ),
          ),
        ],
      ),
    );
  }
}
