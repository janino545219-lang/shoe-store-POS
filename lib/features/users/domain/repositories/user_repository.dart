import '../entities/user_profile.dart';

abstract class UserRepository {
  Stream<List<UserProfile>> watchUsers();
  Future<List<UserProfile>> getUsers();
  Future<void> setActiveStatus(String uid, {required bool isActive});
  Future<void> updateName(String uid, String name);
  Future<UserProfile> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
  });
}
