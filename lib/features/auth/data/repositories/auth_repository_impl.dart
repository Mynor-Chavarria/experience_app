import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.remoteDatasource);

  final AuthRemoteDatasource remoteDatasource;

  @override
  Future<AuthUserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    AuthUserRole role = AuthUserRole.client,
  }) async {
    try {
      return await remoteDatasource.signUpWithEmailAndPassword(
        name: name.trim(),
        email: email.trim(),
        password: password,
        role: role,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(_messageForCode(error.code));
    }
  }

  @override
  Future<AuthUserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await remoteDatasource.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthException(_messageForCode(error.code));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await remoteDatasource.sendPasswordResetEmail(email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForCode(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await remoteDatasource.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForCode(error.code));
    }
  }

  String _messageForCode(String code) {
    return switch (code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account was found for this email.',
      'wrong-password' => 'The password is incorrect.',
      'invalid-credential' => 'The email or password is incorrect.',
      'email-already-in-use' => 'This email is already registered.',
      'weak-password' => 'Use a stronger password.',
      'operation-not-allowed' => 'Email and password sign up is not enabled.',
      'network-request-failed' => 'Check your internet connection.',
      'permission-denied' => 'You do not have permission to access this data.',
      'unavailable' => 'The service is unavailable. Try again.',
      _ => 'Authentication failed. Try again.',
    };
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
