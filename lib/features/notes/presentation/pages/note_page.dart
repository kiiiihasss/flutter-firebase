import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/presentation/widgets/note_card.dart';
import 'package:auth/features/notes/presentation/widgets/note_editor_dialog.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:flutter/material.dart';

/// Halaman daftar catatan dengan fitur pencarian, filter status, dan sinkronisasi Firestore.
class NotePage extends StatefulWidget {
  /// Membuat [NotePage] untuk pengguna dengan [userId].
  const NotePage({
    super.key,
    required this.userId,
    this.noteService,
  });

  /// ID pengguna pemilik catatan di Firestore.
  final String userId;

  /// Service Firestore opsional (dapat di-inject untuk unit/widget test).
  final NoteService? noteService;

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final TextEditingController _searchController = TextEditingController();
  late final NoteService _noteService;
  String _query = '';
  NoteStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _noteService = widget.noteService ?? NoteService();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Membuka dialog editor untuk membuat catatan baru atau mengedit [existing].
  Future<void> _showNoteEditor({NoteItem? existing}) async {
    final result = await showDialog<NoteEditorResult>(
      context: context,
      builder: (_) => NoteEditorDialog(existing: existing),
    );

    if (result == null) return;

    try {
      if (existing == null) {
        await _noteService.addNote(
          userId: widget.userId,
          title: result.title,
          content: result.content,
          status: result.status,
        );
      } else {
        await _noteService.updateNote(
          userId: widget.userId,
          noteId: existing.id,
          title: result.title,
          content: result.content,
          status: result.status,
        );
      }
    } catch (e) {
      _showSnackBar('Gagal menyimpan catatan: $e', isError: true);
    }
  }

  /// Mengubah status catatan [note] menjadi [newStatus] di Firestore.
  Future<void> _changeStatus(NoteItem note, NoteStatus newStatus) async {
    if (note.status == newStatus) return;
    try {
      await _noteService.updateNoteStatus(
        userId: widget.userId,
        noteId: note.id,
        status: newStatus,
      );
    } catch (e) {
      _showSnackBar('Gagal mengubah status: $e', isError: true);
    }
  }

  /// Menghapus [note] dari Firestore dan menampilkan konfirmasi SnackBar.
  Future<void> _deleteNote(NoteItem note) async {
    try {
      await _noteService.deleteNote(
        userId: widget.userId,
        noteId: note.id,
      );
      _showSnackBar('Catatan "${note.title}" dihapus');
    } catch (e) {
      _showSnackBar('Gagal menghapus catatan: $e', isError: true);
    }
  }

  /// Menampilkan pesan notifikasi singkat di bagian bawah layar.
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

  /// Menyaring daftar [notes] berdasarkan filter status dan kata kunci pencarian.
  List<NoteItem> _filterNotes(List<NoteItem> notes) {
    return notes.where((note) {
      if (_selectedStatusFilter != null &&
          note.status != _selectedStatusFilter) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return note.title.toLowerCase().contains(q) ||
          note.content.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNoteEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Catatan Baru'),
      ),
      body: Column(
        children: [
          // Kolom pencarian catatan berdasarkan judul atau isi.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Cari catatan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Deretan chip filter status catatan.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: _selectedStatusFilter == null,
                  onSelected: (_) {
                    setState(() => _selectedStatusFilter = null);
                  },
                ),
                const SizedBox(width: 8),
                ...NoteStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _selectedStatusFilter == status,
                      onSelected: (_) {
                        setState(() => _selectedStatusFilter = status);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Stream real-time daftar catatan dari Cloud Firestore.
          Expanded(
            child: StreamBuilder<List<NoteItem>>(
              stream: _noteService.watchNotes(widget.userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat catatan.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  );
                }

                final notes = snapshot.data ?? const [];
                final filtered = _filterNotes(notes);

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 64,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            notes.isEmpty
                                ? 'Belum ada catatan'
                                : 'Catatan tidak ditemukan',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notes.isEmpty
                                ? 'Tekan tombol "Catatan Baru" untuk membuat catatan pertama Anda.'
                                : 'Coba ubah filter status atau kata kunci lain.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final note = filtered[index];
                    return NoteCard(
                      note: note,
                      onTap: () => _showNoteEditor(existing: note),
                      onStatusChanged: (status) => _changeStatus(note, status),
                      onDelete: () => _deleteNote(note),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
