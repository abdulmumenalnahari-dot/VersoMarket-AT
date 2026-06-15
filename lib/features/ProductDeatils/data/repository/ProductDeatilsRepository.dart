import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/dataProviders/local_data_provider.dart';
import 'package:versomarket/dataProviders/network/Network_info.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/dataProviders/remote_data_provider.dart';
import 'package:versomarket/dataProviders/repository.dart';
import 'package:versomarket/features/ProductDeatils/data/model/ProductDeatilsModel.dart';

class ProductDeatilsRepository extends Repository {
  final RemoteDataProvider remoteDataProvider; //get the data from the internet
  final NetworkInfo networkInfo; //check if the device is connected to internet
  final LocalDataProvider localDataProvider;
  ProductDeatilsRepository(
      {required this.remoteDataProvider,
      required this.networkInfo,
      required this.localDataProvider});

  final Map<String, ProductDeatilsModel> _cache = {};

  Future<Either<Failure, dynamic>> getAllProductDeatils(String id, {bool forceRefresh = false}) async {
    if (!forceRefresh && _cache.containsKey(id)) {
      return Right(_cache[id]!);
    }

    return await sendRequest(
        checkConnection: networkInfo.isConnected,
        remoteFunction: () async {
          ProductDeatilsModel remoteData = await remoteDataProvider.getData(
            url: DataSourceURL.getAllproducts + "/" + id,
            returnType: ProductDeatilsModel.init(),
            retrievedDataType: ProductDeatilsModel.init(),
          );
          _cache[id] = remoteData; // Save to memory cache
          return remoteData;
        },
        getCacheDataFunction: () async {});
  }
}
