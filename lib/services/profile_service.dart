import 'package:cloud_firestore/cloud_firestore.dart';

/// Service untuk membaca dan menyimpan profil pengguna pada koleksi `users/{uid}`.
class ProfileService {
  // ignore: prefer_initializing_formals
  ProfileService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _db.collection('users').doc(uid);
  }

  Future<void> saveProfile({
    required String uid,
    required String email,
    String? displayName,
    String? fcmToken,
  }) async {
    await _userDoc(uid).set(
      {
        'uid': uid,
        'email': email,
        if (displayName != null && displayName.trim().isNotEmpty)
          'displayName': displayName.trim(),
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final snapshot = await _userDoc(uid).get();
    return snapshot.data();
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _userDoc(uid).set(
      {
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
