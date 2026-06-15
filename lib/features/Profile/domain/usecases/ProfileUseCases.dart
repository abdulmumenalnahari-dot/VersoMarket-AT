import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Profile/domain/entities/ProfileEntity.dart';
import 'package:versomarket/features/Profile/domain/repositories/ProfileRepository.dart';

class GetProfileUseCase {
  final ProfileRepository repository;
  GetProfileUseCase(this.repository);

  Future<Either<Failure, ProfileEntity>> call(int userId) =>
      repository.getProfile(userId);
}

class UpdateProfileUseCase {
  final ProfileRepository repository;
  UpdateProfileUseCase(this.repository);

  Future<Either<Failure, ProfileEntity>> call(
          int userId, String fullName, String phone) =>
      repository.updateProfile(userId, fullName, phone);
}
