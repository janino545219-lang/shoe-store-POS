import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../sources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _source;
  AuthRepositoryImpl(this._source);

  @override
  Stream<AppUser?> get authStateChanges => _source.authStateChanges;

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      _source.signIn(email, password);

  @override
  Future<void> signOut() => _source.signOut();

  @override
  Future<AppUser?> getCurrentUser() => _source.getCurrentUser();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _source.sendPasswordResetEmail(email);

  @override
  Future<AppUser> createCashier({
    required String name,
    required String email,
    required String password,
  }) =>
      _source.createCashier(name, email, password);
}
