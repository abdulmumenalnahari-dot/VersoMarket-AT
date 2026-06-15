import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';

abstract class ReviewsRepository {
  Future<Either<Failure, void>> addReview({
    required int userId,
    required int productId,
    required int rating,
    required String comment,
  });
}
