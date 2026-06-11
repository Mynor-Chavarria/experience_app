import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user_entity.dart';

abstract class AuthRemoteDatasource {
  Future<AuthUserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthUserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);
}

class FirebaseAuthRemoteDatasource implements AuthRemoteDatasource {
  const FirebaseAuthRemoteDatasource(this.firebaseAuth);

  final FirebaseAuth firebaseAuth;

  @override
  Future<AuthUserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'No authenticated user was returned.',
      );
    }

    await user.updateDisplayName(name);

    return AuthUserEntity(id: user.uid, email: user.email ?? email);
  }

  @override
  Future<AuthUserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'No authenticated user was returned.',
      );
    }

    return AuthUserEntity(id: user.uid, email: user.email ?? email);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return firebaseAuth.sendPasswordResetEmail(email: email);
  }
}
