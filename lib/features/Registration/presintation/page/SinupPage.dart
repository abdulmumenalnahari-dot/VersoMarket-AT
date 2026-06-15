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
import 'LoginPage.dart';
import 'PhoneAuthPage.dart';

class SinupPage extends StatefulWidget {
  const SinupPage({super.key});

  @override
  State<SinupPage> createState() => _SinupPageState();
}

class _SinupPageState extends State<SinupPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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
    _confirmPasswordController.dispose();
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

    context.read<AuthBloc>().add(SignUpFlexibleEvent(
          identifier: id,
          password: pass,
        ));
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
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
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
                  // ─── Header ───
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(AppTheme.spaceXXL),
                        bottomRight: Radius.circular(AppTheme.spaceXXL),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 50,
                            color: AppTheme.white,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceMD),
                        Text(
                          'إنشاء حساب جديد',
                          style: AppTheme.displayMedium
                              .copyWith(color: AppTheme.white),
                        ),
                        const SizedBox(height: AppTheme.spaceXS),
                        Text(
                          'سجّل بياناتك للبدء بالتسوق',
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
                                    'يمكنك إنشاء حسابك باستخدام البريد الإلكتروني، اسم المستخدم، أو رقم الهاتف',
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
                                if (_detectedType == _IdentifierType.username) {
                                  if (v.trim().length < 3) {
                                    return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
                                  }
                                  if (v.contains(' ')) {
                                    return 'لا يُسمح بالمسافات في اسم المستخدم';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMD),

                          // ── Password fields (hidden for phone) ──
                          if (_detectedType != _IdentifierType.phone) ...[
                            AppTextField(
                              label: 'كلمة المرور',
                              controller: _passwordController,
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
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
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل'
                                  : null,
                            ),
                            const SizedBox(height: AppTheme.spaceMD),
                            AppTextField(
                              label: 'تأكيد كلمة المرور',
                              controller: _confirmPasswordController,
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscureConfirmPassword,
                              textInputAction: TextInputAction.done,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.textHint,
                                ),
                                onPressed: () => setState(() =>
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword),
                              ),
                              validator: (v) {
                                if (v != _passwordController.text) {
                                  return 'كلمتا المرور غير متطابقتين';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppTheme.spaceXL),
                          ],

                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              return AppButton(
                                label: _detectedType == _IdentifierType.phone
                                    ? 'إرسال رمز التحقق (OTP)'
                                    : 'إنشاء الحساب',
                                loading: state is AuthLoading,
                                onPressed: () => _submit(context),
                              );
                            },
                          ),

                          const SizedBox(height: AppTheme.spaceLG),

                          // Back to login
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'سجّل الدخول',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                'لديك حساب بالفعل؟',
                                style: AppTheme.bodyMedium,
                              ),
                            ],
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

enum _IdentifierType { none, email, username, phone }