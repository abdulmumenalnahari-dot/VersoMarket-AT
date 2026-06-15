import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Wallet/domain/entities/WalletEntity.dart';
import 'package:versomarket/features/Wallet/domain/repositories/WalletRepository.dart';

class GetWalletBalanceUseCase {
  final WalletRepository repository;
  GetWalletBalanceUseCase(this.repository);

  Future<Either<Failure, WalletEntity>> call(int userId) =>
      repository.getBalance(userId);
}

class ChargeWalletUseCase {
  final WalletRepository repository;
  ChargeWalletUseCase(this.repository);

  Future<Either<Failure, WalletEntity>> call(int userId, double amount) =>
      repository.chargeWallet(userId, amount);
}
