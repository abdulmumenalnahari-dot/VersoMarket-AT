import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';

abstract class ReviewsRemoteDataSource {
  Future<void> addReview({
    required int userId,
    required int productId,
    required int rating,
    required String comment,
  });
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  final FieldworkApiClient apiClient;

  ReviewsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> addReview({
    required int userId,
    required int productId,
    required int rating,
    required String comment,
  }) async {
    await apiClient.post(DataSourceURL.reviewsAdd, {
      'core_user_id': userId,
      'core_product_id': productId,
      'rating': rating,
      'comment': comment,
    });
  }
}
