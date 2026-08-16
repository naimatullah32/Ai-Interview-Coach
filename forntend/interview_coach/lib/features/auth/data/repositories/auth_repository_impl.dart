import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  @override
  Stream<UserEntity?> get authStateChanges => remote.authStateChanges;

  @override
  UserEntity? get currentUser => remote.currentUser;

  @override
  Future<UserEntity> signInWithGoogle() async {
    try {
      return await remote.signInWithGoogle();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure('Something went wrong during sign in');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await remote.signOut();
    } catch (_) {
      throw const AuthFailure('Sign out failed');
    }
  }
}