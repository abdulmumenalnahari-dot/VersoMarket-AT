import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Reviews/data/datasources/ReviewsRemoteDataSource.dart';
import 'package:versomarket/features/Reviews/domain/repositories/ReviewsRepository.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  final ReviewsRemoteDataSource remoteDataSource;

  ReviewsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> addReview({
    required int userId,
    required int productId,
    required int rating,
    required String comment,
  }) async {
    try {
      await remoteDataSource.addReview(
        userId: userId,
        productId: productId,
        rating: rating,
        comment: comment,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}
