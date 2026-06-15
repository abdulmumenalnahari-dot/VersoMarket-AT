import 'package:equatable/equatable.dart';
import 'package:versomarket/features/Wallet/domain/entities/WalletEntity.dart';

abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final WalletEntity wallet;
  const WalletLoaded({required this.wallet});
  @override
  List<Object?> get props => [wallet];
}

class WalletCharged extends WalletState {
  final WalletEntity wallet;
  const WalletCharged({required this.wallet});
  @override
  List<Object?> get props => [wallet];
}

class WalletError extends WalletState {
  final String message;
  const WalletError({required this.message});
  @override
  List<Object?> get props => [message];
}
