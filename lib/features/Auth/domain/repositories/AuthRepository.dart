import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Auth/domain/entities/UserEntity.dart';

abstract class AuthRepository {
  /// Get current authenticated user (null if not signed in)
  UserEntity? get currentUser;

  /// Stream that emits user on auth state changes
  Stream<UserEntity?> get authStateChanges;

  /// Email & Password Sign In
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Email & Password Sign Up
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  /// Google Sign In
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Phone - Step 1: Send OTP
  Future<Either<Failure, String>> sendPhoneOtp({required String phoneNumber});

  /// Phone - Step 2: Verify OTP
  Future<Either<Failure, UserEntity>> verifyPhoneOtp({
    required String verificationId,
    required String otp,
  });

  /// Send password reset email
  Future<Either<Failure, void>> forgotPassword({required String email});

  /// Sign Out
  Future<Either<Failure, void>> signOut();
}
