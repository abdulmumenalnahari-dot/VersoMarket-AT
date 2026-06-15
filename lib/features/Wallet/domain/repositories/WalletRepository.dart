import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Wallet/domain/entities/WalletEntity.dart';

abstract class WalletRepository {
  Future<Either<Failure, WalletEntity>> getBalance(int userId);
  Future<Either<Failure, WalletEntity>> chargeWallet(int userId, double amount);
}
