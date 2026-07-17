import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/app_user.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        return await _fetchProfile(user.uid);
      } catch (_) {
        return null;
      }
    });
  }

  Future<AppUser> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final profile = await _fetchProfile(cred.user!.uid);
      if (!profile.isActive) {
        await _auth.signOut();
        throw const AuthException('This account has been disabled.');
      }
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthCode(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return _fetchProfile(user.uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthCode(e.code));
    }
  }

  Future<AppUser> createCashier(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final now = Timestamp.now();
      final data = {
        'uid': uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': 'cashier',
        'isActive': true,
        'createdAt': now,
      };
      await _db.collection('users').doc(uid).set(data);
      return AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        role: 'cashier',
        createdAt: now.toDate(),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthCode(e.code));
    }
  }

  Future<AppUser> _fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) throw const AuthException('User profile not found.');
    final d = doc.data()!;
    return AppUser(
      uid: uid,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      role: d['role'] as String? ?? 'cashier',
      isActive: d['isActive'] as bool? ?? true,
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  String _mapAuthCode(String code) => switch (code) {
        'user-not-found' => 'No account found with this email.',
        'wrong-password' => 'Incorrect password.',
        'invalid-email' => 'Invalid email address.',
        'user-disabled' => 'This account has been disabled.',
        'email-already-in-use' => 'Email is already in use.',
        'weak-password' => 'Password is too weak (minimum 6 characters).',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'invalid-credential' => 'Invalid email or password.',
        _ => 'Authentication error. Please try again.',
      };
}
