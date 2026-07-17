import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_repository.dart';
import '../sources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _source;
  UserRepositoryImpl(this._source);

  @override
  Stream<List<UserProfile>> watchUsers() => _source.watchUsers();

  @override
  Future<List<UserProfile>> getUsers() => _source.getUsers();

  @override
  Future<void> setActiveStatus(String uid, {required bool isActive}) =>
      _source.setActiveStatus(uid, isActive: isActive);

  @override
  Future<void> updateName(String uid, String name) => _source.updateName(uid, name);

  @override
  Future<UserProfile> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) => _source.createUser(name: name, email: email, password: password, role: role);
}
