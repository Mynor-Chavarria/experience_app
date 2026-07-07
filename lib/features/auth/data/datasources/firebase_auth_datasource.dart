import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user_entity.dart';

abstract class AuthRemoteDatasource {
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

class FirebaseAuthRemoteDatasource implements AuthRemoteDatasource {
  const FirebaseAuthRemoteDatasource({
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  Future<AuthUserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    AuthUserRole role = AuthUserRole.client,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim();
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'No authenticated user was returned.',
      );
    }

    await user.updateDisplayName(normalizedName);

    final userEmail = user.email ?? normalizedEmail;
    final currentDate = _formatDate(DateTime.now());
    await firestore.collection('users').doc(user.uid).set({
      'id': user.uid,
      'name': normalizedName,
      'email': userEmail,
      'role': role.value,
      'createdAt': currentDate,
      'updatedAt': currentDate,
    });

    return AuthUserEntity(
      id: user.uid,
      name: normalizedName,
      email: userEmail,
      role: role,
    );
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

    final userData = await _getUserData(user.uid);

    return AuthUserEntity(
      id: user.uid,
      name: userData?['name'] as String? ?? user.displayName ?? '',
      email: user.email ?? email,
      role: AuthUserRole.fromValue(userData?['role'] as String?),
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() {
    return firebaseAuth.signOut();
  }

  Future<Map<String, dynamic>?> _getUserData(String userId) async {
    final snapshot = await firestore.collection('users').doc(userId).get();
    return snapshot.data();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
