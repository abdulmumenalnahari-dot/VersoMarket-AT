import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Auth/domain/entities/UserEntity.dart';
import 'package:versomarket/features/Auth/domain/repositories/AuthRepository.dart';

class SignInWithEmailUseCase {
  final AuthRepository repository;
  SignInWithEmailUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) =>
      repository.signInWithEmail(email: email, password: password);
}

class SignUpWithEmailUseCase {
  final AuthRepository repository;
  SignUpWithEmailUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
    required String name,
  }) =>
      repository.signUpWithEmail(email: email, password: password, name: name);
}

class SignInWithGoogleUseCase {
  final AuthRepository repository;
  SignInWithGoogleUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call() => repository.signInWithGoogle();
}

class SendPhoneOtpUseCase {
  final AuthRepository repository;
  SendPhoneOtpUseCase(this.repository);

  Future<Either<Failure, String>> call({required String phoneNumber}) =>
      repository.sendPhoneOtp(phoneNumber: phoneNumber);
}

class VerifyPhoneOtpUseCase {
  final AuthRepository repository;
  VerifyPhoneOtpUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String verificationId,
    required String otp,
  }) =>
      repository.verifyPhoneOtp(verificationId: verificationId, otp: otp);
}

class ForgotPasswordUseCase {
  final AuthRepository repository;
  ForgotPasswordUseCase(this.repository);

  Future<Either<Failure, void>> call({required String email}) =>
      repository.forgotPassword(email: email);
}

class SignOutUseCase {
  final AuthRepository repository;
  SignOutUseCase(this.repository);

  Future<Either<Failure, void>> call() => repository.signOut();
}

class GetCurrentUserUseCase {
  final AuthRepository repository;
  GetCurrentUserUseCase(this.repository);

  UserEntity? call() => repository.currentUser;
}
