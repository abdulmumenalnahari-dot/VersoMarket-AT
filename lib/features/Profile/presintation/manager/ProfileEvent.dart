import 'package:equatable/equatable.dart';

abstract class ProfileApiEvent extends Equatable {
  const ProfileApiEvent();
  @override
  List<Object?> get props => [];
}

class LoadProfileEvent extends ProfileApiEvent {
  final int userId;
  const LoadProfileEvent({required this.userId});
  @override
  List<Object?> get props => [userId];
}

class UpdateProfileEvent extends ProfileApiEvent {
  final int userId;
  final String fullName;
  final String phone;
  const UpdateProfileEvent(
      {required this.userId,
      required this.fullName,
      required this.phone});
  @override
  List<Object?> get props => [userId, fullName, phone];
}
