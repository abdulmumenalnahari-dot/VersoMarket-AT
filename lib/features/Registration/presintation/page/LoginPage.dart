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
import 'SinupPage.dart';
import 'ForgotPasswordPage.dart';
import 'PhoneAuthPage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(); // email / username / phone
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // Detected type shown as hint
  _IdentifierType _detectedType = _IdentifierType.none;

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(_detectIdentifierType);
  }

  void _detectIdentifierType() {
    final v = _identifierController.text.trim();
    setState(() {
      if (v.contains('@')) {
        _detectedType = _IdentifierType.email;
      } else if (RegExp(r'^\+?\d{7,}$').hasMatch(v.replaceAll(' ', ''))) {
        _detectedType = _IdentifierType.phone;
      } else if (v.isNotEmpty) {
        _detectedType = _IdentifierType.username;
      } else {
        _detectedType = _IdentifierType.none;
      }
    });
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _identifierLabel() {
    switch (_detectedType) {
      case _IdentifierType.email:
        return 'البريد الإلكتروني ✉️';
      case _IdentifierType.phone:
        return 'رقم الهاتف 📱';
      case _IdentifierType.username:
        return 'اسم المستخدم 👤';
      default:
        return 'البريد / اسم المستخدم / رقم الهاتف';
    }
  }

  IconData _identifierIcon() {
    switch (_detectedType) {
      case _IdentifierType.email:
        return Icons.email_outlined;
      case _IdentifierType.phone:
        return Icons.phone_android_rounded;
      case _IdentifierType.username:
        return Icons.person_outline_rounded;
      default:
        return Icons.account_circle_outlined;
    }
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final id = _identifierController.text.trim();
    final pass = _passwordController.text;

    if (_detectedType == _IdentifierType.phone) {
      // Phone login → OTP flow
      context.read<AuthBloc>().add(SignInFlexibleEvent(
            identifier: id,
            password: pass,
          ));
    } else {
      context.read<AuthBloc>().add(SignInFlexibleEvent(
            identifier: id,
            password: pass,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
              ));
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
            // Phone OTP sent → navigate to OTP page
            if (state is PhoneOtpSent) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PhoneAuthPage(
                    verificationId: state.verificationId,
                  ),
                ),
              );
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ─── Header Gradient ───
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 52, 24, 44),
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Logo circle
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            size: 56,
                            color: AppTheme.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'VersoMarket',
                          style: AppTheme.displayMedium
                              .copyWith(color: AppTheme.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'سجّل دخولك للمتابعة',
                          style: AppTheme.bodyMedium
                              .copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  // ─── Form ───
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceXL),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppTheme.spaceSM),

                          // ── Info chip ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.08),
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMD),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline_rounded,
                                    size: 16, color: AppTheme.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'يمكنك تسجيل الدخول بالبريد الإلكتروني، اسم المستخدم، أو رقم الهاتف',
                                    style: AppTheme.caption
                                        .copyWith(color: AppTheme.primary),
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMD),

                          // ── Identifier field ──
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: AppTextField(
                              key: ValueKey(_detectedType),
                              label: _identifierLabel(),
                              controller: _identifierController,
                              prefixIcon: _identifierIcon(),
                              keyboardType: _detectedType == _IdentifierType.phone
                                  ? TextInputType.phone
                                  : TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'هذا الحقل مطلوب';
                                }
                                return null;
                              },
                            ),
                          ),

                          const SizedBox(height: AppTheme.spaceMD),

                          // ── Password field (hidden for phone) ──
                          if (_detectedType != _IdentifierType.phone)
                            AppTextField(
                              label: 'كلمة المرور',
                              controller: _passwordController,
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.textHint,
                                ),
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) {
                                if (_detectedType == _IdentifierType.phone) {
                                  return null; // no password for phone login
                                }
                                if (v == null || v.length < 6) {
                                  return 'كلمة المرور 6 أحرف على الأقل';
                                }
                                return null;
                              },
                            ),

                          // ── Forgot password ──
                          if (_detectedType != _IdentifierType.phone)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgotPasswordPage()),
                                ),
                                child: Text(
                                  'نسيت كلمة المرور؟',
                                  style: AppTheme.bodyMedium
                                      .copyWith(color: AppTheme.primary),
                                ),
                              ),
                            ),

                          const SizedBox(height: AppTheme.spaceMD),

                          // ── Login Button ──
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              final isLoading = state is AuthLoading;
                              return AppButton(
                                label: _detectedType == _IdentifierType.phone
                                    ? 'إرسال رمز التحقق'
                                    : 'تسجيل الدخول',
                                loading: isLoading,
                                onPressed: () => _submit(context),
                              );
                            },
                          ),

                          const SizedBox(height: AppTheme.spaceLG),

                          // ── Divider ──
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                child:
                                    Text('أو', style: AppTheme.bodyMedium),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),

                          const SizedBox(height: AppTheme.spaceLG),

                          // ── Google Sign-In ──
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              return OutlinedButton.icon(
                                onPressed: () => context
                                    .read<AuthBloc>()
                                    .add(SignInWithGoogleEvent()),
                                icon: const Icon(Icons.g_mobiledata_rounded,
                                    size: 32, color: Colors.red),
                                label: const Text(
                                    'تسجيل الدخول بواسطة Google',
                                    style: TextStyle(color: Colors.black87)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMD),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: AppTheme.spaceLG),

                          // ── Create account ──
                          AppButton(
                            label: 'إنشاء حساب جديد',
                            variant: AppButtonVariant.outlined,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SinupPage()),
                            ),
                          ),

                          const SizedBox(height: AppTheme.spaceLG),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Identifier type enum ───
enum _IdentifierType { none, email, username, phone }