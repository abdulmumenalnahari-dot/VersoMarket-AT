import 'package:bloc/bloc.dart';
import 'package:versomarket/features/Auth/domain/entities/AuthFailure.dart';
import 'package:versomarket/features/Auth/domain/usecases/AuthUseCases.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthEvent.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthState.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailUseCase signInWithEmailUseCase;
  final SignUpWithEmailUseCase signUpWithEmailUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final SendPhoneOtpUseCase sendPhoneOtpUseCase;
  final VerifyPhoneOtpUseCase verifyPhoneOtpUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final SignOutUseCase signOutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  AuthBloc({
    required this.signInWithEmailUseCase,
    required this.signUpWithEmailUseCase,
    required this.signInWithGoogleUseCase,
    required this.sendPhoneOtpUseCase,
    required this.verifyPhoneOtpUseCase,
    required this.forgotPasswordUseCase,
    required this.signOutUseCase,
    required this.getCurrentUserUseCase,
  }) : super(AuthInitial()) {
    on<CheckAuthEvent>(_onCheckAuth);
    on<SignInWithEmailEvent>(_onSignInWithEmail);
    on<SignInFlexibleEvent>(_onSignInFlexible);
    on<SignUpWithEmailEvent>(_onSignUpWithEmail);
    on<SignUpFlexibleEvent>(_onSignUpFlexible);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SendPhoneOtpEvent>(_onSendPhoneOtp);
    on<VerifyPhoneOtpEvent>(_onVerifyPhoneOtp);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<SignOutEvent>(_onSignOut);
  }

  void _onCheckAuth(CheckAuthEvent event, Emitter<AuthState> emit) {
    final user = getCurrentUserUseCase();
    if (user != null) {
      emit(Authenticated(user: user));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onSignInWithEmail(
      SignInWithEmailEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signInWithEmailUseCase(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'فشل تسجيل الدخول')),
      (user) => emit(Authenticated(user: user)),
    );
  }

  /// Detects identifier type and routes to the correct sign-in method.
  Future<void> _onSignInFlexible(
      SignInFlexibleEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final id = event.identifier.trim();

    // ── Phone number: starts with +, 00, or is all digits ──
    final isPhone = RegExp(r'^(\+|00)?\d{7,15}$').hasMatch(id.replaceAll(' ', ''));
    // ── Email: contains @ ──
    final isEmail = id.contains('@');

    if (isPhone) {
      // Route through PhoneAuth OTP flow
      final phone = id.startsWith('+') ? id : '+967${id.replaceAll(RegExp(r'^0+'), '')}';
      final result = await sendPhoneOtpUseCase(phoneNumber: phone);
      result.fold(
        (failure) => emit(AuthError(
            message: failure is AuthFailure ? failure.message : 'تعذر إرسال OTP')),
        (verificationId) => emit(PhoneOtpSent(verificationId: verificationId)),
      );
    } else if (isEmail) {
      // Normal email/password sign-in
      final result = await signInWithEmailUseCase(
        email: id,
        password: event.password,
      );
      result.fold(
        (failure) => emit(AuthError(
            message: failure is AuthFailure ? failure.message : 'فشل تسجيل الدخول')),
        (user) => emit(Authenticated(user: user)),
      );
    } else {
      // Username: append default domain to make a Firebase-compatible email
      final syntheticEmail = '$id@versomarket.user';
      final result = await signInWithEmailUseCase(
        email: syntheticEmail,
        password: event.password,
      );
      result.fold(
        (failure) => emit(AuthError(
            message: 'اسم المستخدم أو كلمة المرور غير صحيحة')),
        (user) => emit(Authenticated(user: user)),
      );
    }
  }

  Future<void> _onSignUpWithEmail(
      SignUpWithEmailEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signUpWithEmailUseCase(
      email: event.email,
      password: event.password,
      name: event.name,
    );
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'Signup failed')),
      (user) => emit(Authenticated(user: user)),
    );
  }

  /// Detects identifier type and routes to the correct sign-up method.
  Future<void> _onSignUpFlexible(
      SignUpFlexibleEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final id = event.identifier.trim();

    final isPhone = RegExp(r'^(\+|00)?\d{7,15}$').hasMatch(id.replaceAll(' ', ''));
    final isEmail = id.contains('@');

    if (isPhone) {
      // For phone sign-up, we just trigger the OTP flow. 
      // The actual account is created upon OTP verification.
      final phone = id.startsWith('+') ? id : '+967${id.replaceAll(RegExp(r'^0+'), '')}';
      final result = await sendPhoneOtpUseCase(phoneNumber: phone);
      result.fold(
        (failure) => emit(AuthError(
            message: failure is AuthFailure ? failure.message : 'تعذر إرسال OTP')),
        (verificationId) => emit(PhoneOtpSent(verificationId: verificationId)),
      );
    } else if (isEmail) {
      // Normal email/password sign-up
      final name = id.split('@').first;
      final result = await signUpWithEmailUseCase(
        email: id,
        password: event.password,
        name: name,
      );
      result.fold(
        (failure) => emit(AuthError(
            message: failure is AuthFailure ? failure.message : 'فشل إنشاء الحساب')),
        (user) => emit(Authenticated(user: user)),
      );
    } else {
      // Username sign-up
      final syntheticEmail = '$id@versomarket.user';
      final result = await signUpWithEmailUseCase(
        email: syntheticEmail,
        password: event.password,
        name: id,
      );
      result.fold(
        (failure) => emit(AuthError(
            message: failure is AuthFailure ? failure.message : 'فشل إنشاء الحساب أو المستخدم موجود')),
        (user) => emit(Authenticated(user: user)),
      );
    }
  }

  Future<void> _onSignInWithGoogle(
      SignInWithGoogleEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signInWithGoogleUseCase();
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'Google sign-in failed')),
      (user) => emit(Authenticated(user: user)),
    );
  }

  Future<void> _onSendPhoneOtp(
      SendPhoneOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await sendPhoneOtpUseCase(phoneNumber: event.phoneNumber);
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'Failed to send OTP')),
      (verificationId) => emit(PhoneOtpSent(verificationId: verificationId)),
    );
  }

  Future<void> _onVerifyPhoneOtp(
      VerifyPhoneOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await verifyPhoneOtpUseCase(
      verificationId: event.verificationId,
      otp: event.otp,
    );
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'Invalid OTP')),
      (user) => emit(Authenticated(user: user)),
    );
  }

  Future<void> _onForgotPassword(
      ForgotPasswordEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await forgotPasswordUseCase(email: event.email);
    result.fold(
      (failure) => emit(AuthError(
          message: failure is AuthFailure ? failure.message : 'Failed to send email')),
      (_) => emit(PasswordResetEmailSent()),
    );
  }

  Future<void> _onSignOut(SignOutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await signOutUseCase();
    emit(Unauthenticated());
  }
}
