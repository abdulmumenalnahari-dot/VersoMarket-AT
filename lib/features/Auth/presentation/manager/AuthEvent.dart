import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthEvent extends AuthEvent {}

class SignInWithEmailEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInWithEmailEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// Flexible login: identifier can be email, username, or phone number.
/// The Bloc will detect the type and route accordingly.
class SignInFlexibleEvent extends AuthEvent {
  final String identifier; // email / username / phone
  final String password;

  const SignInFlexibleEvent(
      {required this.identifier, required this.password});

  @override
  List<Object?> get props => [identifier, password];
}

class SignUpWithEmailEvent extends AuthEvent {
  final String email;
  final String password;
  final String name;

  const SignUpWithEmailEvent({
    required this.email,
    required this.password,
    required this.name,
  });

  @override
  List<Object?> get props => [email, password, name];
}

/// Flexible sign-up: identifier can be email, username, or phone.
class SignUpFlexibleEvent extends AuthEvent {
  final String identifier;
  final String password;

  const SignUpFlexibleEvent({
    required this.identifier,
    required this.password,
  });

  @override
  List<Object?> get props => [identifier, password];
}

class SignInWithGoogleEvent extends AuthEvent {}

class SendPhoneOtpEvent extends AuthEvent {
  final String phoneNumber;

  const SendPhoneOtpEvent({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyPhoneOtpEvent extends AuthEvent {
  final String verificationId;
  final String otp;

  const VerifyPhoneOtpEvent({required this.verificationId, required this.otp});

  @override
  List<Object?> get props => [verificationId, otp];
}

class ForgotPasswordEvent extends AuthEvent {
  final String email;

  const ForgotPasswordEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class SignOutEvent extends AuthEvent {}
