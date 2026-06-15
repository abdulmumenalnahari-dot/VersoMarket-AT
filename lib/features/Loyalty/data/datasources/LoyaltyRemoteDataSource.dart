import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';

class LoyaltyModel {
  final int userId;
  final int points;
  final String? tier;

  const LoyaltyModel({
    required this.userId,
    required this.points,
    this.tier,
  });

  factory LoyaltyModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyModel(
      userId:
          (json['core_user_id'] ?? json['user_id'] ?? json['id'] ?? 0) as int,
      points: (json['points'] ?? json['loyalty_points'] ?? 0) as int,
      tier: json['tier']?.toString() ?? json['level']?.toString(),
    );
  }

  /// Default/empty model when API is not available
  factory LoyaltyModel.empty(int userId) =>
      LoyaltyModel(userId: userId, points: 0);
}

abstract class LoyaltyRemoteDataSource {
  Future<LoyaltyModel> getLoyaltyPoints(int userId);
}

class LoyaltyRemoteDataSourceImpl implements LoyaltyRemoteDataSource {
  final FieldworkApiClient apiClient;

  LoyaltyRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<LoyaltyModel> getLoyaltyPoints(int userId) async {
    // Returns null when endpoint is 404 (not yet deployed)
    final data = await apiClient.get(DataSourceURL.loyaltyPoints(userId));
    if (data == null || data is! Map<String, dynamic>) {
      return LoyaltyModel.empty(userId);
    }
    return LoyaltyModel.fromJson(data);
  }
}
