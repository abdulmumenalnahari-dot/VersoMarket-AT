import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/util/common.dart';
import 'package:versomarket/core/widgets/AppButton.dart';
import 'package:versomarket/core/widgets/AppTextField.dart';
import 'package:versomarket/main.dart';
import '../../../../injection_container.dart';
import '../../../Shell/MainShell.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthBloc.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthEvent.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthState.dart';

class PhoneAuthPage extends StatefulWidget {
  final String? verificationId; // Pre-filled when navigated from flexible login
  const PhoneAuthPage({super.key, this.verificationId});

  @override
  State<PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<PhoneAuthPage> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _otpSent = false;
  String _verificationId = '';

  @override
  void initState() {
    super.initState();
    // If launched from flexible login with a pre-sent OTP
    if (widget.verificationId != null && widget.verificationId!.isNotEmpty) {
      _otpSent = true;
      _verificationId = widget.verificationId!;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppTheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
            if (state is PhoneOtpSent) {
              setState(() {
                _otpSent = true;
                _verificationId = state.verificationId;
              });
            }
            if (state is Authenticated) {
              token = state.user.uid;
              cachedData(key: 'token', data: token);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MainShell()),
                (_) => false,
              );
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.phone_android_rounded,
                    size: 80,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: AppTheme.spaceLG),
                  Text(
                    'تسجيل الدخول برقم الهاتف',
                    style: AppTheme.headingLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceSM),
                  Text(
                    _otpSent 
                        ? 'تم إرسال رمز التحقق إلى رقمك. يرجى إدخاله أدناه.'
                        : 'أدخل رقم هاتفك لتلقي رمز التحقق (OTP).',
                    style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXXL),

                  if (!_otpSent) ...[
                    AppTextField(
                      label: 'رقم الهاتف (مع الرمز الدولي)',
                      controller: _phoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: AppTheme.spaceXXL),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return AppButton(
                          label: 'إرسال الرمز',
                          loading: state is AuthLoading,
                          onPressed: () {
                            if (_phoneController.text.isNotEmpty) {
                              context.read<AuthBloc>().add(
                                    SendPhoneOtpEvent(
                                      phoneNumber: _phoneController.text.trim(),
                                    ),
                                  );
                            }
                          },
                        );
                      },
                    ),
                  ] else ...[
                    AppTextField(
                      label: 'رمز التحقق (OTP)',
                      controller: _otpController,
                      prefixIcon: Icons.password_rounded,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: AppTheme.spaceXXL),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return AppButton(
                          label: 'تأكيد الرمز',
                          loading: state is AuthLoading,
                          onPressed: () {
                            if (_otpController.text.isNotEmpty) {
                              context.read<AuthBloc>().add(
                                    VerifyPhoneOtpEvent(
                                      verificationId: _verificationId,
                                      otp: _otpController.text.trim(),
                                    ),
                                  );
                            }
                          },
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
