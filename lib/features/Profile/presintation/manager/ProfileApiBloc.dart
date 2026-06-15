import 'package:bloc/bloc.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Profile/domain/usecases/ProfileUseCases.dart';
import 'ProfileEvent.dart';
import 'ProfileState.dart';

class ProfileApiBloc extends Bloc<ProfileApiEvent, ProfileApiState> {
  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  ProfileApiBloc({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
  }) : super(ProfileApiInitial()) {
    on<LoadProfileEvent>(_onLoad);
    on<UpdateProfileEvent>(_onUpdate);
  }

  Future<void> _onLoad(
      LoadProfileEvent event, Emitter<ProfileApiState> emit) async {
    emit(ProfileApiLoading());
    final result = await getProfileUseCase(event.userId);
    result.fold(
      (f) => emit(ProfileApiError(message: mapFailureToMessage(f))),
      (p) => emit(ProfileApiLoaded(profile: p)),
    );
  }

  Future<void> _onUpdate(
      UpdateProfileEvent event, Emitter<ProfileApiState> emit) async {
    emit(ProfileApiLoading());
    final result = await updateProfileUseCase(
        event.userId, event.fullName, event.phone);
    result.fold(
      (f) => emit(ProfileApiError(message: mapFailureToMessage(f))),
      (p) => emit(ProfileApiUpdated(profile: p)),
    );
  }
}
