import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/user_profile.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _col = 'users';

  Stream<List<UserProfile>> watchUsers() {
    return _db
        .collection(_col)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(_fromDoc).toList());
  }

  Future<List<UserProfile>> getUsers() async {
    final snap = await _db.collection(_col).orderBy('createdAt', descending: true).get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<void> setActiveStatus(String uid, {required bool isActive}) async {
    await _db.collection(_col).doc(uid).update({'isActive': isActive});
  }

  Future<void> updateName(String uid, String name) async {
    await _db.collection(_col).doc(uid).update({'name': name.trim()});
  }

  Future<UserProfile> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    // Use a secondary Firebase app so creating the account doesn't sign out the admin
    final secondaryApp = await Firebase.initializeApp(
      name: 'create_user_${DateTime.now().millisecondsSinceEpoch}',
      options: Firebase.app().options,
    );
    try {
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      final now = Timestamp.now();
      await _db.collection(_col).doc(uid).set({
        'uid': uid,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': role,
        'isActive': true,
        'createdAt': now,
      });
      return UserProfile(
        uid: uid,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        role: role,
        isActive: true,
        createdAt: DateTime.now(),
      );
    } finally {
      await secondaryApp.delete();
    }
  }

  UserProfile _fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      role: d['role'] as String? ?? 'cashier',
      isActive: d['isActive'] as bool? ?? true,
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
