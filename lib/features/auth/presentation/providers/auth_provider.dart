import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/send_password_reset_email_usecase.dart';
import '../../domain/usecases/sign_in_with_email_and_password_usecase.dart';
import '../../domain/usecases/sign_up_with_email_and_password_usecase.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((_) {
  return FirebaseAuth.instance;
});

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>(
  (ref) => FirebaseAuthRemoteDatasource(ref.watch(firebaseAuthProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authRemoteDatasourceProvider)),
);

final signInWithEmailAndPasswordUsecaseProvider =
    Provider<SignInWithEmailAndPasswordUsecase>(
      (ref) =>
          SignInWithEmailAndPasswordUsecase(ref.watch(authRepositoryProvider)),
    );

final signUpWithEmailAndPasswordUsecaseProvider =
    Provider<SignUpWithEmailAndPasswordUsecase>(
      (ref) =>
          SignUpWithEmailAndPasswordUsecase(ref.watch(authRepositoryProvider)),
    );

final sendPasswordResetEmailUsecaseProvider =
    Provider<SendPasswordResetEmailUsecase>(
      (ref) => SendPasswordResetEmailUsecase(ref.watch(authRepositoryProvider)),
    );

class AuthController extends AsyncNotifier<AuthUserEntity?> {
  @override
  AuthUserEntity? build() => null;

  Future<AuthUserEntity?> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(signInWithEmailAndPasswordUsecaseProvider)(
        email: email,
        password: password,
      ),
    );
    return state.valueOrNull;
  }

  Future<AuthUserEntity?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(signUpWithEmailAndPasswordUsecaseProvider)(
        name: name,
        email: email,
        password: password,
      ),
    );
    return state.valueOrNull;
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    final result = await AsyncValue.guard(
      () => ref.read(sendPasswordResetEmailUsecaseProvider)(email),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return false;
    }

    return true;
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUserEntity?>(AuthController.new);
