import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Auth/data/datasources/AuthRemoteDataSource.dart';
import 'package:versomarket/features/Auth/data/models/UserModel.dart';
import 'package:versomarket/features/Auth/domain/entities/AuthFailure.dart';
import 'package:versomarket/features/Auth/domain/entities/UserEntity.dart';
import 'package:versomarket/features/Auth/domain/repositories/AuthRepository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;

  AuthRepositoryImpl({required this.remote});

  Failure _handleException(dynamic e) {
    if (e is FirebaseAuthException) {
      return AuthFailure(message: e.message ?? "فشل في المصادقة");
    }
    if (e is Exception) {
      return AuthFailure(message: e.toString().replaceAll('Exception: ', ''));
    }
    return AuthFailure(message: e.toString());
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final user = await remote.signInWithEmail(email, password);
      return Right(user);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final user = await remote.signUpWithEmail(email, password, name);
      return Right(user);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      final user = await remote.signInWithGoogle();
      return Right(user);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, String>> sendPhoneOtp({required String phoneNumber}) async {
    try {
      final verificationId = await remote.sendPhoneOtp(phoneNumber);
      return Right(verificationId);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyPhoneOtp({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final user = await remote.verifyPhoneOtp(verificationId, otp);
      return Right(user);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword({required String email}) async {
    try {
      await remote.forgotPassword(email);
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remote.signOut();
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges => remote.authStateChanges().map(
        (u) => u != null ? UserModel.fromFirebaseUser(u) : null,
      );

  @override
  UserEntity? get currentUser => remote.currentUser();
}
