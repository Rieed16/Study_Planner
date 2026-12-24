import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note_model.dart';
import '../storage/database_helper.dart';

/// Service Cloud Firestore untuk CRUD catatan pada subcollection `users/{uid}/notes`.
class NoteService {
  // ignore: prefer_initializing_formals
  NoteService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notesCollection(String uid) {
    return _db.collection('users').doc(uid).collection('notes');
  }

  /// Stream realtime untuk `StreamBuilder` di UI.
  Stream<QuerySnapshot<Map<String, dynamic>>> notesStream(String uid) {
    return _notesCollection(uid)
        .orderBy('isImportant', descending: true)
        .snapshots();
  }

  Future<String> addNote(String uid, NoteModel note) async {
    final docRef = await _notesCollection(uid).add({
      'title': note.title,
      'content': note.content,
      'course': note.course,
      'isImportant': note.isImportant,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future<void> updateNote(String uid, String docId, NoteModel note) async {
    await _notesCollection(uid).doc(docId).update({
      'title': note.title,
      'content': note.content,
      'course': note.course,
      'isImportant': note.isImportant,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote(String uid, String docId) async {
    await _notesCollection(uid).doc(docId).delete();
  }

  Future<List<NoteModel>> fetchNotes(String uid) async {
    final snapshot = await _notesCollection(uid).get();
    return snapshot.docs
        .map((doc) => NoteModel.fromJson(doc.data()))
        .toList();
  }

  /// Menyinkronkan catatan dari Firestore ke cache lokal SQLite.
  Future<void> syncToLocal(String uid, DatabaseHelper db) async {
    final cloudNotes = await fetchNotes(uid);
    for (final note in cloudNotes) {
      await db.insertNote(note);
    }
  }
}
