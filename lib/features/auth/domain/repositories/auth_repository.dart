import '../entities/app_user.dart';

abstract class AuthRepository {
  /// Stream that emits null on sign-out, AppUser on sign-in.
  Stream<AppUser?> get authStateChanges;

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();

  /// Returns null if no session is active.
  Future<AppUser?> getCurrentUser();

  Future<void> sendPasswordResetEmail(String email);

  /// Admin-only: creates a new cashier account.
  Future<AppUser> createCashier({
    required String name,
    required String email,
    required String password,
  });
}
