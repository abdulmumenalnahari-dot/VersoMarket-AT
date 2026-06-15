import 'package:bloc/bloc.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Wallet/domain/usecases/WalletUseCases.dart';
import 'WalletEvent.dart';
import 'WalletState.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletBalanceUseCase getBalanceUseCase;
  final ChargeWalletUseCase chargeWalletUseCase;

  WalletBloc({
    required this.getBalanceUseCase,
    required this.chargeWalletUseCase,
  }) : super(WalletInitial()) {
    on<LoadWalletBalanceEvent>(_onLoadBalance);
    on<ChargeWalletEvent>(_onCharge);
  }

  Future<void> _onLoadBalance(
      LoadWalletBalanceEvent event, Emitter<WalletState> emit) async {
    emit(WalletLoading());
    final result = await getBalanceUseCase(event.userId);
    result.fold(
      (f) => emit(WalletError(message: mapFailureToMessage(f))),
      (w) => emit(WalletLoaded(wallet: w)),
    );
  }

  Future<void> _onCharge(
      ChargeWalletEvent event, Emitter<WalletState> emit) async {
    emit(WalletLoading());
    final result = await chargeWalletUseCase(event.userId, event.amount);
    result.fold(
      (f) => emit(WalletError(message: mapFailureToMessage(f))),
      (w) => emit(WalletCharged(wallet: w)),
    );
  }
}
