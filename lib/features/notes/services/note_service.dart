import 'package:auth/features/notes/models/note_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Layanan CRUD untuk mengelola catatan pengguna di Cloud Firestore.
///
/// Data disimpan terisolasi per pengguna pada path: `users/{userId}/notes/{noteId}`.
class NoteService {
  /// Membuat [NoteService] dengan [firestore] opsional untuk kebutuhan pengujian.
  NoteService({this.firestore});

  /// Instance [FirebaseFirestore] yang dapat di-inject.
  final FirebaseFirestore? firestore;

  // Getter lazy agar FirebaseFirestore.instance tidak dipanggil sebelum Firebase.initializeApp().
  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  /// Mengembalikan referensi sub-koleksi `notes` milik pengguna [userId].
  CollectionReference<Map<String, dynamic>> _notesRef(String userId) {
    return _db.collection('users').doc(userId).collection('notes');
  }

  /// Memantau daftar catatan milik [userId] secara real-time, diurutkan dari yang terbaru.
  Stream<List<NoteItem>> watchNotes(String userId) {
    return _notesRef(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NoteItem.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Menambahkan catatan baru ke Firestore untuk [userId].
  Future<void> addNote({
    required String userId,
    required String title,
    required String content,
    NoteStatus status = NoteStatus.todo,
  }) async {
    await _notesRef(userId).add({
      'title': title.trim(),
      'content': content.trim(),
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Memperbarui judul, isi, dan status pada catatan [noteId] milik [userId].
  Future<void> updateNote({
    required String userId,
    required String noteId,
    required String title,
    required String content,
    NoteStatus status = NoteStatus.todo,
  }) async {
    await _notesRef(userId).doc(noteId).update({
      'title': title.trim(),
      'content': content.trim(),
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Memperbarui [status] catatan [noteId] tanpa mengubah judul maupun isi.
  Future<void> updateNoteStatus({
    required String userId,
    required String noteId,
    required NoteStatus status,
  }) async {
    await _notesRef(userId).doc(noteId).update({
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Menghapus catatan [noteId] milik [userId] dari Firestore.
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    await _notesRef(userId).doc(noteId).delete();
  }
}
