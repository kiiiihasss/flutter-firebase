import 'package:cloud_firestore/cloud_firestore.dart';

/// Pilihan status pengerjaan untuk setiap catatan.
enum NoteStatus {
  /// Catatan baru yang belum dikerjakan.
  todo('todo', 'Belum Selesai'),

  /// Catatan yang sedang dalam proses pengerjaan.
  inProgress('in_progress', 'Proses'),

  /// Catatan yang sudah selesai.
  done('done', 'Selesai');

  const NoteStatus(this.value, this.label);

  /// Nilai string yang disimpan ke field `status` di Firestore.
  final String value;

  /// Label yang ditampilkan pada antarmuka pengguna.
  final String label;

  /// Mengonversi nilai string dari Firestore menjadi [NoteStatus].
  ///
  /// Jika [raw] bernilai `null` atau tidak dikenali, dikembalikan ke [NoteStatus.todo].
  static NoteStatus fromValue(String? raw) {
    for (final status in NoteStatus.values) {
      if (status.value == raw) {
        return status;
      }
    }
    return NoteStatus.todo;
  }
}

/// Model data catatan milik pengguna yang disimpan di Cloud Firestore.
class NoteItem {
  /// Membuat instance [NoteItem].
  const NoteItem({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.status = NoteStatus.todo,
  });

  /// ID dokumen unik dari Firestore.
  final String id;

  /// Judul catatan.
  final String title;

  /// Isi atau deskripsi catatan.
  final String content;

  /// Waktu terakhir catatan dibuat atau diperbarui.
  final DateTime updatedAt;

  /// Status pengerjaan catatan saat ini.
  final NoteStatus status;

  /// Membuat [NoteItem] dari data dokumen Firestore [map] dan ID [id].
  factory NoteItem.fromMap(String id, Map<String, dynamic> map) {
    final rawTimestamp = map['updatedAt'];
    // Antisipasi serverTimestamp() yang masih null sesaat ketika write offline/lokal.
    final updatedAt = rawTimestamp is Timestamp
        ? rawTimestamp.toDate()
        : DateTime.now();

    return NoteItem(
      id: id,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      updatedAt: updatedAt,
      status: NoteStatus.fromValue(map['status'] as String?),
    );
  }

  /// Mengubah objek [NoteItem] menjadi Map yang siap disimpan ke Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'status': status.value,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Membuat salinan [NoteItem] dengan perubahan pada properti tertentu.
  NoteItem copyWith({
    String? title,
    String? content,
    DateTime? updatedAt,
    NoteStatus? status,
  }) {
    return NoteItem(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
    );
  }
}
