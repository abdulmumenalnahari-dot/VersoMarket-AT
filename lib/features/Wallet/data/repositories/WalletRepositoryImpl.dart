import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Wallet/data/datasources/WalletRemoteDataSource.dart';
import 'package:versomarket/features/Wallet/domain/entities/WalletEntity.dart';
import 'package:versomarket/features/Wallet/domain/repositories/WalletRepository.dart';

class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;

  WalletRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WalletEntity>> getBalance(int userId) async {
    try {
      final wallet = await remoteDataSource.getBalance(userId);
      return Right(wallet);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, WalletEntity>> chargeWallet(
      int userId, double amount) async {
    try {
      final wallet = await remoteDataSource.chargeWallet(userId, amount);
      return Right(wallet);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}
