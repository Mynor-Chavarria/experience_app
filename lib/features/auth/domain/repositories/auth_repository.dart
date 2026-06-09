import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<AuthUserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);
}
