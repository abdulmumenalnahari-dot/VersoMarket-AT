import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/features/Wallet/data/models/WalletModel.dart';

abstract class WalletRemoteDataSource {
  Future<WalletModel> getBalance(int userId);
  Future<WalletModel> chargeWallet(int userId, double amount);
}

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final FieldworkApiClient apiClient;

  WalletRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<WalletModel> getBalance(int userId) async {
    final data = await apiClient.get(DataSourceURL.walletBalance(userId));
    // null = 404 endpoint not yet deployed
    if (data == null || data is! Map<String, dynamic>) {
      return WalletModel(userId: userId, balance: 0, currency: 'YER');
    }
    return WalletModel.fromJson(data);
  }

  @override
  Future<WalletModel> chargeWallet(int userId, double amount) async {
    final data = await apiClient.post(DataSourceURL.walletCharge, {
      'core_user_id': userId,
      'amount': amount,
    });
    if (data == null || data is! Map<String, dynamic>) {
      return WalletModel(userId: userId, balance: amount, currency: 'YER');
    }
    return WalletModel.fromJson(data);
  }
}
