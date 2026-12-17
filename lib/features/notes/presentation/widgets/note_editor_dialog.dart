import 'package:auth/features/notes/models/note_item.dart';
import 'package:flutter/material.dart';

/// Hasil input dari [NoteEditorDialog] saat pengguna menekan tombol Simpan.
typedef NoteEditorResult = ({String title, String content, NoteStatus status});

/// Dialog form untuk menambahkan catatan baru atau mengedit catatan yang sudah ada.
class NoteEditorDialog extends StatefulWidget {
  /// Membuat [NoteEditorDialog], dengan [existing] opsional untuk mode edit.
  const NoteEditorDialog({super.key, this.existing});

  /// Data catatan lama apabila dialog dibuka dalam mode edit.
  final NoteItem? existing;

  @override
  State<NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<NoteEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late NoteStatus _status;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _contentController =
        TextEditingController(text: widget.existing?.content ?? '');
    _status = widget.existing?.status ?? NoteStatus.todo;
  }

  @override
  void dispose() {
    // Controller di-dispose di dalam State dialog agar aman terhadap animasi penutupan dialog.
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// Memvalidasi input dan mengembalikan data catatan ke pemanggil dialog.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop<NoteEditorResult>((
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      status: _status,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Tambah Catatan' : 'Edit Catatan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Isi Catatan',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Isi catatan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<NoteStatus>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: NoteStatus.values
                    .map(
                      (status) => DropdownMenuItem<NoteStatus>(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
