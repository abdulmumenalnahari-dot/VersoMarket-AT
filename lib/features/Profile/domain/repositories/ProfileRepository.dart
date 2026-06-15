import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Profile/domain/entities/ProfileEntity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, ProfileEntity>> getProfile(int userId);
  Future<Either<Failure, ProfileEntity>> updateProfile(
      int userId, String fullName, String phone);
}
