class WalletEntity {
  final int userId;
  final double balance;
  final String currency;

  const WalletEntity({
    required this.userId,
    required this.balance,
    this.currency = 'YER',
  });
}
