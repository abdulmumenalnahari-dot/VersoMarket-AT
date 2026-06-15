import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Reviews/domain/repositories/ReviewsRepository.dart';

class AddReviewUseCase {
  final ReviewsRepository repository;
  AddReviewUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required int userId,
    required int productId,
    required int rating,
    required String comment,
  }) =>
      repository.addReview(
        userId: userId,
        productId: productId,
        rating: rating,
        comment: comment,
      );
}
