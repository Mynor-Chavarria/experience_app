import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailAndPasswordUsecase {
  const SignInWithEmailAndPasswordUsecase(this.repository);

  final AuthRepository repository;

  Future<AuthUserEntity> call({
    required String email,
    required String password,
  }) {
    return repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
