import 'dart:math';
import 'PaymentGateway.dart';

class MockPaymentGatewayImpl implements PaymentGateway {
  @override
  Future<PaymentResult> processPayment({
    required double amount,
    required PaymentMethod method,
    required String orderId,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    final String mockTransactionId = 'TXN-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}';

    if (method == PaymentMethod.cash) {
      return PaymentResult(
        status: PaymentStatus.completed,
        transactionId: mockTransactionId,
        message: 'تم اختيار الدفع عند الاستلام',
      );
    }

    if (method == PaymentMethod.card || method == PaymentMethod.bankTransfer) {
      // Simulate an 80% success rate
      final isSuccess = Random().nextDouble() > 0.2;
      if (isSuccess) {
        return PaymentResult(
          status: PaymentStatus.completed,
          transactionId: mockTransactionId,
          message: 'تم الدفع بنجاح',
        );
      } else {
        return PaymentResult(
          status: PaymentStatus.failed,
          transactionId: mockTransactionId,
          message: 'تم رفض العملية من البنك',
        );
      }
    }

    return PaymentResult(
      status: PaymentStatus.failed,
      transactionId: '',
      message: 'طريقة دفع غير معروفة',
    );
  }
}
