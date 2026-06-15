import 'package:equatable/equatable.dart';
import 'package:versomarket/dataProviders/error/failures.dart';

class AuthFailure extends Failure {
  final String message;

  AuthFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

// Extend the mapFailureToMessage function logic for Auth
String mapAuthFailureToMessage(AuthFailure failure) {
  return failure.message;
}
