import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Profile/data/datasources/ProfileRemoteDataSource.dart';
import 'package:versomarket/features/Profile/domain/entities/ProfileEntity.dart';
import 'package:versomarket/features/Profile/domain/repositories/ProfileRepository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProfileEntity>> getProfile(int userId) async {
    try {
      final profile = await remoteDataSource.getProfile(userId);
      if (profile == null) {
        // API not yet available — return a placeholder
        return Right(ProfileEntity(
          userId: userId,
          fullName: 'المستخدم',
          email: '',
          phone: '',
        ));
      }
      return Right(profile);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile(
      int userId, String fullName, String phone) async {
    try {
      final profile =
          await remoteDataSource.updateProfile(userId, fullName, phone);
      if (profile == null) {
        return Right(ProfileEntity(
          userId: userId,
          fullName: fullName,
          email: '',
          phone: phone,
        ));
      }
      return Right(profile);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}
