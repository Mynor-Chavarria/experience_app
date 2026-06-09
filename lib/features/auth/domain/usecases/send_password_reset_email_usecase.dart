import '../repositories/auth_repository.dart';

class SendPasswordResetEmailUsecase {
  const SendPasswordResetEmailUsecase(this.repository);

  final AuthRepository repository;

  Future<void> call(String email) {
    return repository.sendPasswordResetEmail(email);
  }
}
