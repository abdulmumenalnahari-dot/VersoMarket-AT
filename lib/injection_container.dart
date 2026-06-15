import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ── Core & DataProviders ──────────────────────────────────────────────────────
import 'core/services/AnalyticsService.dart';
import 'core/services/NotificationService.dart';
import 'core/services/DeepLinkService.dart';
import 'dataProviders/local_data_provider.dart';
import 'dataProviders/network/Network_info.dart';
import 'dataProviders/network/fieldwork_api_client.dart';
import 'dataProviders/remote_data_provider.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
import 'features/Auth/data/datasources/AuthRemoteDataSource.dart';
import 'features/Auth/data/repositories/AuthRepositoryImpl.dart';
import 'features/Auth/domain/repositories/AuthRepository.dart';
import 'features/Auth/domain/usecases/AuthUseCases.dart';
import 'features/Auth/presentation/manager/AuthBloc.dart';

// ── Cart ──────────────────────────────────────────────────────────────────────
import 'features/Cart/data/datasources/CartLocalDataSource.dart';
import 'features/Cart/data/datasources/CartRemoteDataSource.dart';
import 'features/Cart/data/repositories/CartRepositoryImpl.dart';
import 'features/Cart/domain/repositories/CartRepository.dart';
import 'features/Cart/domain/usecases/CartUseCases.dart';
import 'features/Cart/presentation/manager/CartBloc.dart';

// ── Order ─────────────────────────────────────────────────────────────────────
import 'features/Order/data/datasources/OrderLocalDataSource.dart';
import 'features/Order/data/datasources/OrderRemoteDataSource.dart';
import 'features/Order/data/repositories/OrderRepositoryImpl.dart';
import 'features/Order/domain/repositories/OrderRepository.dart';
import 'features/Order/domain/usecases/OrderUseCases.dart';
import 'features/Order/presentation/manager/OrderBloc.dart';

// ── Product ───────────────────────────────────────────────────────────────────
import 'features/Product/data/repository/ProductRepository.dart';
import 'features/Product/presintation/manager/Product_bloc.dart';
import 'features/ProductDeatils/data/repository/ProductDeatilsRepository.dart';
import 'features/ProductDeatils/presintation/manager/ProductDeatils_bloc.dart';
import 'features/Registration/data/repository/RegistrationRepository.dart';
import 'features/Home/data/repository/HomeRepository.dart';
import 'features/Home/presintation/manager/Home_bloc.dart';

// ── Wallet ────────────────────────────────────────────────────────────────────
import 'features/Wallet/data/datasources/WalletRemoteDataSource.dart';
import 'features/Wallet/data/repositories/WalletRepositoryImpl.dart';
import 'features/Wallet/domain/repositories/WalletRepository.dart';
import 'features/Wallet/domain/usecases/WalletUseCases.dart';
import 'features/Wallet/presentation/manager/WalletBloc.dart';

// ── Profile (API) ─────────────────────────────────────────────────────────────
import 'features/Profile/data/datasources/ProfileRemoteDataSource.dart';
import 'features/Profile/data/repositories/ProfileRepositoryImpl.dart';
import 'features/Profile/domain/repositories/ProfileRepository.dart';
import 'features/Profile/domain/usecases/ProfileUseCases.dart';
import 'features/Profile/presintation/manager/ProfileApiBloc.dart';

// ── Reviews ───────────────────────────────────────────────────────────────────
import 'features/Reviews/data/datasources/ReviewsRemoteDataSource.dart';
import 'features/Reviews/data/repositories/ReviewsRepositoryImpl.dart';
import 'features/Reviews/domain/repositories/ReviewsRepository.dart';
import 'features/Reviews/domain/usecases/AddReviewUseCase.dart';

// ── Promo ─────────────────────────────────────────────────────────────────────
import 'features/Promo/data/datasources/PromoRemoteDataSource.dart';

// ── Notifications ─────────────────────────────────────────────────────────────
import 'features/Notifications/data/datasources/NotificationsRemoteDataSource.dart';

// ── Loyalty ───────────────────────────────────────────────────────────────────
import 'features/Loyalty/data/datasources/LoyaltyRemoteDataSource.dart';

final sl = GetIt.instance;

Future<void> init() async {
  print('start injection');

  // ── External ─────────────────────────────────────────────────────────────────
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => InternetConnection());

  // ── Core Services ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => AnalyticsService());
  sl.registerLazySingleton(() => NotificationService());
  sl.registerLazySingleton(() => DeepLinkService());

  // ── Network ───────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<RemoteDataProvider>(
      () => RemoteDataProvider(client: sl()));
  sl.registerLazySingleton<LocalDataProvider>(
      () => LocalDataProvider(sharedPreferences: sl()));

  // ── Fieldwork API Client (shared by all Fieldwork features) ───────────────────
  sl.registerLazySingleton<FieldworkApiClient>(
      () => FieldworkApiClient(client: sl()));

  // ── Features ──────────────────────────────────────────────────────────────────
  _initProductFeature();
  _initRegistrationFeature();
  _initProductDetailsFeature();
  _initHomeFeature();
  _initCartFeature();
  _initOrderFeature();
  _initAuthFeature();
  _initWalletFeature();
  _initProfileApiFeature();
  _initReviewsFeature();
  _initPromoFeature();
  _initNotificationsFeature();
  _initLoyaltyFeature();
}

// ── Product ───────────────────────────────────────────────────────────────────

void _initProductFeature() {
  sl.registerFactory(() => Product_bloc(repository: sl()));
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepository(
      remoteDataProvider: sl(),
      localDataProvider: sl(),
      networkInfo: sl(),
    ),
  );
}

void _initRegistrationFeature() {
  sl.registerLazySingleton<RegistrationRepository>(
    () => RegistrationRepository(
      remoteDataProvider: sl(),
      localDataProvider: sl(),
      networkInfo: sl(),
    ),
  );
}

void _initProductDetailsFeature() {
  sl.registerFactory(() => ProductDeatils_bloc(repository: sl()));
  sl.registerLazySingleton<ProductDeatilsRepository>(
    () => ProductDeatilsRepository(
      remoteDataProvider: sl(),
      localDataProvider: sl(),
      networkInfo: sl(),
    ),
  );
}

void _initHomeFeature() {
  sl.registerFactory(() => Home_bloc(repository: sl()));
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepository(
      remoteDataProvider: sl(),
      localDataProvider: sl(),
      networkInfo: sl(),
    ),
  );
}

// ── Cart ──────────────────────────────────────────────────────────────────────

void _initCartFeature() {
  // Bloc
  sl.registerFactory(() => CartBloc(
        getCartUseCase: sl(),
        addToCartUseCase: sl(),
        updateCartItemUseCase: sl(),
        clearCartUseCase: sl(),
      ));

  // UseCases
  sl.registerLazySingleton(() => GetCartUseCase(sl()));
  sl.registerLazySingleton(() => AddToCartUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCartItemUseCase(sl()));
  sl.registerLazySingleton(() => ClearCartUseCase(sl()));

  // Repository — now uses Fieldwork API for remote
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<CartLocalDataSource>(
    () => CartLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Order ─────────────────────────────────────────────────────────────────────

void _initOrderFeature() {
  // Bloc
  sl.registerFactory(() => OrderBloc(
        getMyOrdersUseCase: sl(),
        placeOrderUseCase: sl(),
      ));

  // UseCases
  sl.registerLazySingleton(() => GetMyOrdersUseCase(sl()));
  sl.registerLazySingleton(() => PlaceOrderUseCase(sl()));

  // Repository — now uses Fieldwork API for remote
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
    ),
  );

  // DataSources
  sl.registerLazySingleton<OrderLocalDataSource>(
    () => OrderLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Auth ──────────────────────────────────────────────────────────────────────

void _initAuthFeature() {
  sl.registerFactory(() => AuthBloc(
        signInWithEmailUseCase: sl(),
        signUpWithEmailUseCase: sl(),
        signInWithGoogleUseCase: sl(),
        sendPhoneOtpUseCase: sl(),
        verifyPhoneOtpUseCase: sl(),
        forgotPasswordUseCase: sl(),
        signOutUseCase: sl(),
        getCurrentUserUseCase: sl(),
      ));

  sl.registerLazySingleton(() => SignInWithEmailUseCase(sl()));
  sl.registerLazySingleton(() => SignUpWithEmailUseCase(sl()));
  sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => SendPhoneOtpUseCase(sl()));
  sl.registerLazySingleton(() => VerifyPhoneOtpUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      auth: FirebaseAuth.instance,
      googleSignIn: GoogleSignIn(),
      apiClient: sl(),
    ),
  );
}

// ── Wallet ────────────────────────────────────────────────────────────────────

void _initWalletFeature() {
  sl.registerFactory(() => WalletBloc(
        getBalanceUseCase: sl(),
        chargeWalletUseCase: sl(),
      ));

  sl.registerLazySingleton(() => GetWalletBalanceUseCase(sl()));
  sl.registerLazySingleton(() => ChargeWalletUseCase(sl()));

  sl.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Profile API ───────────────────────────────────────────────────────────────

void _initProfileApiFeature() {
  sl.registerFactory(() => ProfileApiBloc(
        getProfileUseCase: sl(),
        updateProfileUseCase: sl(),
      ));

  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));

  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Reviews ───────────────────────────────────────────────────────────────────

void _initReviewsFeature() {
  sl.registerLazySingleton(() => AddReviewUseCase(sl()));
  sl.registerLazySingleton<ReviewsRepository>(
    () => ReviewsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ReviewsRemoteDataSource>(
    () => ReviewsRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Promo ─────────────────────────────────────────────────────────────────────

void _initPromoFeature() {
  sl.registerLazySingleton<PromoRemoteDataSource>(
    () => PromoRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Notifications ─────────────────────────────────────────────────────────────

void _initNotificationsFeature() {
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(apiClient: sl()),
  );
}

// ── Loyalty ───────────────────────────────────────────────────────────────────

void _initLoyaltyFeature() {
  sl.registerLazySingleton<LoyaltyRemoteDataSource>(
    () => LoyaltyRemoteDataSourceImpl(apiClient: sl()),
  );
}