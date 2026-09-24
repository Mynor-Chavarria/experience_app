import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../../core/messaging/device_messaging_service.dart';
import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/send_password_reset_email_usecase.dart';
import '../../domain/usecases/sign_in_with_email_and_password_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/sign_up_with_email_and_password_usecase.dart';

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>(
  (ref) => FirebaseAuthRemoteDatasource(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  ),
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

final signOutUsecaseProvider = Provider<SignOutUsecase>(
  (ref) => SignOutUsecase(ref.watch(authRepositoryProvider)),
);

class AuthController extends AsyncNotifier<AuthUserEntity?> {
  @override
  AuthUserEntity? build() {
    final messagingService = ref.read(deviceMessagingServiceProvider);
    unawaited(messagingService.initialize());

    final currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (currentUserId != null) {
      unawaited(messagingService.registerCurrentDeviceForUser(currentUserId));
    }

    return null;
  }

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
    final user = state.valueOrNull;
    if (user != null) {
      await ref
          .read(deviceMessagingServiceProvider)
          .registerCurrentDeviceForUser(user.id);
    }
    return user;
  }

  Future<AuthUserEntity?> signUp({
    required String name,
    required String email,
    required String password,
    AuthUserRole role = AuthUserRole.client,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(signUpWithEmailAndPasswordUsecaseProvider)(
        name: name,
        email: email,
        password: password,
        role: role,
      ),
    );
    final user = state.valueOrNull;
    if (user != null) {
      await ref
          .read(deviceMessagingServiceProvider)
          .registerCurrentDeviceForUser(user.id);
    }
    return user;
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

  Future<bool> signOut() async {
    state = const AsyncLoading();
    await ref.read(deviceMessagingServiceProvider).unregisterCurrentDevice();
    final result = await AsyncValue.guard(
      () => ref.read(signOutUsecaseProvider)(),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return false;
    }

    state = const AsyncData(null);
    return true;
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUserEntity?>(AuthController.new);
