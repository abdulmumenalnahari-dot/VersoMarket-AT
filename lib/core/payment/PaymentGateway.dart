enum PaymentStatus { pending, completed, failed, refunded }
enum PaymentMethod { cash, card, bankTransfer }

class PaymentResult {
  final PaymentStatus status;
  final String transactionId;
  final String? message;

  PaymentResult({
    required this.status,
    required this.transactionId,
    this.message,
  });
}

abstract class PaymentGateway {
  Future<PaymentResult> processPayment({
    required double amount,
    required PaymentMethod method,
    required String orderId,
  });
}
