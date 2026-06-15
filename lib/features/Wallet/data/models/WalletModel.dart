import 'package:versomarket/features/Wallet/domain/entities/WalletEntity.dart';

class WalletModel extends WalletEntity {
  const WalletModel({
    required super.userId,
    required super.balance,
    super.currency,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      userId: (json['core_user_id'] ?? json['user_id'] ?? 0) as int,
      balance: _toDouble(json['balance'] ?? json['amount']),
      currency: json['currency']?.toString() ?? 'YER',
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}
