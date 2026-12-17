import 'package:auth/features/notes/models/note_item.dart';
import 'package:flutter/material.dart';

/// Kartu tampilan satu item catatan beserta badge status dan tombol hapus.
class NoteCard extends StatelessWidget {
  /// Membuat [NoteCard] untuk menampilkan [note].
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onStatusChanged,
    required this.onDelete,
  });

  /// Data catatan yang akan ditampilkan.
  final NoteItem note;

  /// Callback saat kartu diketuk untuk mengedit catatan.
  final VoidCallback onTap;

  /// Callback saat pengguna memilih status baru dari badge menu.
  final ValueChanged<NoteStatus> onStatusChanged;

  /// Callback saat pengguna menekan tombol hapus.
  final VoidCallback onDelete;

  /// Memformat [date] ke format `dd/MM/yyyy HH:mm`.
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} $hour:$minute';
  }

  /// Menentukan warna latar badge sesuai [status] catatan.
  Color _statusBackgroundColor(NoteStatus status, ColorScheme scheme) {
    switch (status) {
      case NoteStatus.todo:
        return scheme.surfaceContainerHighest;
      case NoteStatus.inProgress:
        return scheme.tertiaryContainer;
      case NoteStatus.done:
        return scheme.primaryContainer;
    }
  }

  /// Menentukan warna teks badge sesuai [status] catatan.
  Color _statusForegroundColor(NoteStatus status, ColorScheme scheme) {
    switch (status) {
      case NoteStatus.todo:
        return scheme.onSurfaceVariant;
      case NoteStatus.inProgress:
        return scheme.onTertiaryContainer;
      case NoteStatus.done:
        return scheme.onPrimaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = _statusBackgroundColor(note.status, theme.colorScheme);
    final fg = _statusForegroundColor(note.status, theme.colorScheme);

    return Card(
      child: ListTile(
        title: Row(
          children: [
            Expanded(
              child: Text(
                note.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            // Menu dropdown cepat untuk mengganti status langsung dari daftar catatan.
            PopupMenuButton<NoteStatus>(
              initialValue: note.status,
              tooltip: 'Ubah status',
              onSelected: onStatusChanged,
              itemBuilder: (context) => NoteStatus.values
                  .map(
                    (status) => PopupMenuItem<NoteStatus>(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  note.status.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(note.updatedAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        onTap: onTap,
        trailing: IconButton(
          onPressed: onDelete,
          tooltip: 'Hapus catatan',
          icon: Icon(
            Icons.delete_outline,
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}
