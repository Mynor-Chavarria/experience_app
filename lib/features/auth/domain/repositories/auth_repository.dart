import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<AuthUserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    AuthUserRole role = AuthUserRole.client,
  });

  Future<AuthUserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
