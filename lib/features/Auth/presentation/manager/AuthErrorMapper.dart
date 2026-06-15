import 'package:firebase_auth/firebase_auth.dart';

class AuthErrorMapper {
  static String map(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
        case 'credential-already-in-use':
          return 'هذا الحساب مسجل مسبقاً، يرجى تسجيل الدخول.';
        case 'user-not-found':
          return 'لا يوجد حساب مرتبط بهذا المعرف.';
        case 'wrong-password':
          return 'كلمة المرور غير صحيحة، تأكد من كتابتها بشكل صحيح.';
        case 'invalid-credential':
          return 'بيانات تسجيل الدخول غير صحيحة.';
        case 'invalid-email':
          return 'تنسيق البريد الإلكتروني أو اسم المستخدم غير صحيح.';
        case 'user-disabled':
          return 'تم حظر هذا الحساب، يرجى التواصل مع الدعم.';
        case 'too-many-requests':
          return 'تم حظر الحساب مؤقتاً بسبب كثرة المحاولات الخاطئة. جرب لاحقاً.';
        case 'operation-not-allowed':
          return 'هذه العملية غير مسموحة حالياً.';
        case 'weak-password':
          return 'كلمة المرور ضعيفة جداً.';
        case 'invalid-verification-code':
          return 'رمز التحقق (OTP) غير صحيح.';
        case 'invalid-verification-id':
          return 'حدث خطأ أثناء التحقق، يرجى إعادة طلب الرمز.';
        case 'session-expired':
          return 'انتهت صلاحية الجلسة، يرجى المحاولة مرة أخرى.';
        default:
          return 'حدث خطأ في المصادقة: ${error.message}';
      }
    }
    return 'حدث خطأ غير متوقع: $error';
  }
}
