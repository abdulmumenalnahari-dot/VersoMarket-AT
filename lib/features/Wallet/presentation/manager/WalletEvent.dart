import 'package:equatable/equatable.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

class LoadWalletBalanceEvent extends WalletEvent {
  final int userId;
  const LoadWalletBalanceEvent({required this.userId});
  @override
  List<Object?> get props => [userId];
}

class ChargeWalletEvent extends WalletEvent {
  final int userId;
  final double amount;
  const ChargeWalletEvent({required this.userId, required this.amount});
  @override
  List<Object?> get props => [userId, amount];
}
