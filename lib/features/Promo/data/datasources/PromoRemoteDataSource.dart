import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';

class PromoResult {
  final bool isValid;
  final double discountPercent;
  final String? message;

  const PromoResult({
    required this.isValid,
    required this.discountPercent,
    this.message,
  });

  factory PromoResult.fromJson(Map<String, dynamic> json) {
    return PromoResult(
      isValid: json['valid'] == true || json['is_valid'] == true,
      discountPercent: _toDouble(json['discount'] ?? json['discount_percent']),
      message: json['message']?.toString(),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}

abstract class PromoRemoteDataSource {
  Future<PromoResult> validatePromo(String code);
}

class PromoRemoteDataSourceImpl implements PromoRemoteDataSource {
  final FieldworkApiClient apiClient;

  PromoRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PromoResult> validatePromo(String code) async {
    final data = await apiClient.post(DataSourceURL.promoValidate, {
      'code': code,
    });
    return PromoResult.fromJson(data as Map<String, dynamic>);
  }
}
