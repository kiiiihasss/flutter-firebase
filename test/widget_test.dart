import 'dart:async';

import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/utils/firebase_auth_error_mapper.dart';
import 'package:auth/core/utils/validators.dart';
import 'package:auth/features/auth/presentation/pages/login_page.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/presentation/pages/note_page.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  Stream<User?> get userChanges => const Stream<User?>.empty();

  @override
  User? get currentUser => null;
}

class _FakeNoteService extends NoteService {
  final _controller = StreamController<List<NoteItem>>.broadcast();
  final List<NoteItem> _items = [];

  @override
  Stream<List<NoteItem>> watchNotes(String userId) async* {
    yield List<NoteItem>.from(_items);
    yield* _controller.stream;
  }

  @override
  Future<void> addNote({
    required String userId,
    required String title,
    required String content,
    NoteStatus status = NoteStatus.todo,
  }) async {
    _items.insert(
      0,
      NoteItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        content: content.trim(),
        updatedAt: DateTime.now(),
        status: status,
      ),
    );
    _controller.add(List<NoteItem>.from(_items));
  }
}

void main() {
  group('Validators', () {
    test('validates email format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });

    test('validates password length', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('validates confirm password match', () {
      expect(Validators.confirmPassword('123456', '654321'), isNotNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });
  });

  group('FirebaseAuthErrorMapper', () {
    test('maps known error codes to Indonesian messages', () {
      expect(
        FirebaseAuthErrorMapper.fromCode('email-already-in-use'),
        'Email sudah terdaftar. Silakan login.',
      );
    });
  });

  group('SessionStorageService', () {
    test('saves and clears login session with SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SessionStorageService();

      await storage.saveLoginSession(
        email: 'user@example.com',
        saveLogin: true,
      );
      expect(await storage.isSaveLoginEnabled(), isTrue);
      expect(await storage.isLoggedIn(), isTrue);
      expect(await storage.getSavedEmail(), 'user@example.com');

      await storage.clearSessionOnSignOut();
      expect(await storage.isLoggedIn(), isFalse);
      expect(await storage.getSavedEmail(), 'user@example.com');
    });
  });

  group('NoteItem', () {
    test('parses fromMap and serializes toMap', () {
      final now = DateTime(2026, 12, 16, 8, 30);
      final note = NoteItem.fromMap('abc', {
        'title': 'Judul',
        'content': 'Isi',
        'status': 'in_progress',
        'updatedAt': Timestamp.fromDate(now),
      });

      expect(note.id, 'abc');
      expect(note.title, 'Judul');
      expect(note.content, 'Isi');
      expect(note.status, NoteStatus.inProgress);
      expect(note.updatedAt, now);
      expect(note.toMap()['title'], 'Judul');
      expect(note.toMap()['status'], 'in_progress');
    });
  });

  testWidgets('LoginPage renders email, password, save login, and buttons', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'save_login': true,
      'saved_email': 'saved@example.com',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authService: _FakeAuthService(),
          sessionStorage: SessionStorageService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Simpan login'), findsOneWidget);
    expect(find.text('saved@example.com'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('NotePage shows empty state and allows adding a note', (
    WidgetTester tester,
  ) async {
    final fakeNoteService = _FakeNoteService();

    await tester.pumpWidget(
      MaterialApp(
        home: NotePage(
          userId: 'user-1',
          noteService: fakeNoteService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada catatan'), findsOneWidget);

    await tester.tap(find.text('Catatan Baru'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul'),
      'Belanja',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Isi Catatan'),
      'Beli kopi dan susu',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Beli kopi dan susu'), findsOneWidget);
  });
}
