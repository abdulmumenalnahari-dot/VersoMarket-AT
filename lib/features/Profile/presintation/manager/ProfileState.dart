import 'package:equatable/equatable.dart';
import 'package:versomarket/features/Profile/domain/entities/ProfileEntity.dart';

abstract class ProfileApiState extends Equatable {
  const ProfileApiState();
  @override
  List<Object?> get props => [];
}

class ProfileApiInitial extends ProfileApiState {}

class ProfileApiLoading extends ProfileApiState {}

class ProfileApiLoaded extends ProfileApiState {
  final ProfileEntity profile;
  const ProfileApiLoaded({required this.profile});
  @override
  List<Object?> get props => [profile];
}

class ProfileApiUpdated extends ProfileApiState {
  final ProfileEntity profile;
  const ProfileApiUpdated({required this.profile});
  @override
  List<Object?> get props => [profile];
}

class ProfileApiError extends ProfileApiState {
  final String message;
  const ProfileApiError({required this.message});
  @override
  List<Object?> get props => [message];
}
