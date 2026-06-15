import 'dart:async';
import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:versomarket/features/Auth/data/models/UserModel.dart';
import 'package:versomarket/features/Auth/domain/entities/UserEntity.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthErrorMapper.dart';
import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';

abstract class AuthRemoteDataSource {
  Future<UserEntity> signInWithEmail(String email, String password);
  Future<UserEntity> signUpWithEmail(String email, String password, String name);
  Future<UserEntity> signInWithGoogle();
  Future<String> sendPhoneOtp(String phoneNumber);
  Future<UserEntity> verifyPhoneOtp(String verificationId, String otp);
  Future<void> forgotPassword(String email);
  Future<void> signOut();
  Stream<User?> authStateChanges();
  UserEntity? currentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FieldworkApiClient apiClient;

  AuthRemoteDataSourceImpl({
    required FirebaseAuth auth,
    required GoogleSignIn googleSignIn,
    required this.apiClient,
  })  : _auth = auth,
        _googleSignIn = googleSignIn;

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    bool apiSuccess = false;

    // 1. API Login
    try {
      await apiClient.post('/api/auth/login', {
        'username': email, // Send email/username as username
        'password': password,
      });
      apiSuccess = true;
      log('[Auth Sync] API Login success for: $email');
    } catch (e) {
      log('[Auth Sync] API Login failed: $e');
    }

    // 2. Firebase Login
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      
      // If Firebase succeeded but API failed, silently create API user
      if (!apiSuccess) {
         try {
            await apiClient.post('/api/auth/register', {
              'username': email.split('@').first,
              'email': email.contains('@') ? email : '$email@versomarket.user',
              'password': password,
            });
            log('[Auth Sync] Silently created user on API');
         } catch (e) {
            log('[Auth Sync] Silent API register failed: $e');
         }
      }

      return UserModel.fromFirebaseUser(cred.user!);
    } on FirebaseAuthException catch (e) {
      if ((e.code == 'user-not-found' || e.code == 'invalid-credential' || e.code == 'wrong-password') && apiSuccess) {
         // API succeeded but Firebase doesn't have this user. Create silently.
         try {
           final cred = await _auth.createUserWithEmailAndPassword(email: email.contains('@') ? email : '$email@versomarket.user', password: password);
           log('[Auth Sync] Silently created user on Firebase');
           return UserModel.fromFirebaseUser(cred.user!);
         } catch (createErr) {
           throw Exception("فشل التزامن مع Firebase: ${AuthErrorMapper.map(createErr)}");
         }
      }
      throw Exception(AuthErrorMapper.map(e));
    } catch (e) {
      throw Exception(AuthErrorMapper.map(e));
    }
  }

  @override
  Future<UserEntity> signUpWithEmail(String email, String password, String name) async {
    try {
      // 1. Firebase Register
      final cred = await _auth.createUserWithEmailAndPassword(email: email.contains('@') ? email : '$email@versomarket.user', password: password);
      await cred.user?.updateDisplayName(name);
      
      // 2. API Register
      try {
         await apiClient.post('/api/auth/register', {
           'username': name,
           'email': email,
           'password': password,
         });
         log('[Auth Sync] Created user on API successfully');
      } catch (e) {
         log('[Auth Sync] API Register failed: $e');
      }
      
      if (cred.user == null) throw Exception("Failed to sign up");
      return UserModel.fromFirebaseUser(cred.user!);
    } catch (e) {
      throw Exception(AuthErrorMapper.map(e));
    }
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    try {
      final googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) throw Exception("تم إلغاء تسجيل الدخول باستخدام Google");
      
      final googleAuth = await googleAccount.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      final cred = await _auth.signInWithCredential(credential);
      if (cred.user == null) throw Exception("فشل تسجيل الدخول باستخدام Google");
      return UserModel.fromFirebaseUser(cred.user!);
    } catch (e) {
      throw Exception(AuthErrorMapper.map(e));
    }
  }

  @override
  Future<String> sendPhoneOtp(String phoneNumber) async {
    final completer = Completer<String>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Automatic sign in on some devices
        final cred = await _auth.signInWithCredential(credential);
        completer.complete(cred.user?.uid ?? '');
      },
      verificationFailed: (FirebaseAuthException e) {
        completer.completeError(e);
      },
      codeSent: (String verificationId, int? resendToken) {
        completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) {
            completer.complete(verificationId);
        }
      },
    );
    return completer.future;
  }

  @override
  Future<UserEntity> verifyPhoneOtp(String verificationId, String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      final cred = await _auth.signInWithCredential(credential);
      if (cred.user == null) throw Exception("Failed to verify OTP");

      // 3. Sync Phone user with API
      final phone = cred.user!.phoneNumber ?? '';
      if (phone.isNotEmpty) {
        final dummyPassword = 'PhoneUser@${phone.replaceAll('+', '')}';
        try {
          await apiClient.post('/api/auth/login', {
            'username': phone,
            'password': dummyPassword,
          });
          log('[Auth Sync] API Phone Login success');
        } catch (_) {
          try {
            await apiClient.post('/api/auth/register', {
              'username': phone,
              'email': '$phone@versomarket.phone',
              'password': dummyPassword,
            });
            log('[Auth Sync] API Phone Register success');
          } catch (e) {
            log('[Auth Sync] API Phone Sync failed: $e');
          }
        }
      }

      return UserModel.fromFirebaseUser(cred.user!);
    } catch (e) {
      throw Exception(AuthErrorMapper.map(e));
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      var actionCodeSettings = ActionCodeSettings(
        url: 'https://versomarket-45583.firebaseapp.com/reset', // Deep link to return to
        handleCodeInApp: true,
        androidPackageName: 'com.Alnhari.stylemart',
        androidInstallApp: true,
        androidMinimumVersion: '1',
      );
      await _auth.sendPasswordResetEmail(
        email: email,
        actionCodeSettings: actionCodeSettings,
      );
    } catch (e) {
      throw Exception(AuthErrorMapper.map(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  UserEntity? currentUser() {
    final user = _auth.currentUser;
    return user != null ? UserModel.fromFirebaseUser(user) : null;
  }
}
