import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/features/Profile/data/models/ProfileModel.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel?> getProfile(int userId);
  Future<ProfileModel?> updateProfile(
      int userId, String fullName, String phone);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FieldworkApiClient apiClient;

  ProfileRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ProfileModel?> getProfile(int userId) async {
    // Returns null if 404 (endpoint not yet deployed)
    final data = await apiClient.get(DataSourceURL.profileGet(userId));
    if (data == null || data is! Map<String, dynamic>) return null;
    return ProfileModel.fromJson(data);
  }

  @override
  Future<ProfileModel?> updateProfile(
      int userId, String fullName, String phone) async {
    final data = await apiClient.put(DataSourceURL.profileUpdate(userId), {
      'full_name': fullName,
      'phone': phone,
    });
    if (data == null || data is! Map<String, dynamic>) return null;
    return ProfileModel.fromJson(data);
  }
}
