import 'package:equatable/equatable.dart';
import 'package:versomarket/features/Auth/domain/entities/UserEntity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PhoneOtpSent extends AuthState {
  final String verificationId;

  const PhoneOtpSent({required this.verificationId});

  @override
  List<Object?> get props => [verificationId];
}

class PasswordResetEmailSent extends AuthState {}
