import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpWithEmailAndPasswordUsecase {
  const SignUpWithEmailAndPasswordUsecase(this.repository);

  final AuthRepository repository;

  Future<AuthUserEntity> call({
    required String name,
    required String email,
    required String password,
    AuthUserRole role = AuthUserRole.client,
  }) {
    return repository.signUpWithEmailAndPassword(
      name: name,
      email: email,
      password: password,
      role: role,
    );
  }
}
