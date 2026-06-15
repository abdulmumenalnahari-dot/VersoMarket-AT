import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppButton.dart';
import 'package:versomarket/core/widgets/AppTextField.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartBloc.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartEvent.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderBloc.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderEvent.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderState.dart';
import 'package:versomarket/features/Promo/presentation/widget/PromoCodeWidget.dart';
import 'package:versomarket/features/Order/presentation/widget/InvoiceDownloadButton.dart';

import '../../../Shell/MainShell.dart';

class CheckoutPage extends StatefulWidget {
  final double totalAmount;
  final int itemsCount;

  const CheckoutPage({
    super.key,
    required this.totalAmount,
    required this.itemsCount,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  /// Fieldwork API payment method strings
  String _paymentMethod = 'cash';
  double _discountPercent = 0;

  double get _subtotal => widget.totalAmount;
  double get _delivery => 1500; // Fixed delivery in YER
  double get _discount => _subtotal * (_discountPercent / 100);
  double get _total => _subtotal + _delivery - _discount;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submitOrder() {
    if (!_formKey.currentState!.validate()) return;

    if (_paymentMethod == 'card' || _paymentMethod == 'wallet') {
      _showPaymentBottomSheet();
    } else {
      context.read<OrderBloc>().add(PlaceOrderEvent(
            totalAmount: _total,
            paymentMethod: _paymentMethod,
            itemsCount: widget.itemsCount,
            address: _addressController.text.trim(),
            phone: _phoneController.text.trim(),
          ));
    }
  }

  void _showPaymentBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXL)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: AppTheme.spaceLG,
          right: AppTheme.spaceLG,
          top: AppTheme.spaceXL,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('الدفع الآمن الافتراضي', style: AppTheme.headingLarge, textAlign: TextAlign.center),
              const SizedBox(height: AppTheme.spaceLG),
              if (_paymentMethod == 'card') ...[
                const AppTextField(label: 'رقم البطاقة', prefixIcon: Icons.credit_card_rounded),
                const SizedBox(height: AppTheme.spaceMD),
                const Row(
                  children: [
                    Expanded(child: AppTextField(label: 'تاريخ الانتهاء', prefixIcon: Icons.date_range_rounded)),
                    SizedBox(width: AppTheme.spaceMD),
                    Expanded(child: AppTextField(label: 'CVV', prefixIcon: Icons.security_rounded)),
                  ],
                ),
              ] else if (_paymentMethod == 'wallet') ...[
                const AppTextField(label: 'رقم حساب المحفظة', prefixIcon: Icons.account_balance_wallet_rounded),
              ],
              const SizedBox(height: AppTheme.spaceXL),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _processVirtualPayment();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('ادفع الآن', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
              const SizedBox(height: AppTheme.spaceXL),
            ],
          ),
        ),
      ),
    );
  }

  void _processVirtualPayment() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.primary),
            SizedBox(height: 16),
            Text('جاري معالجة الدفع بشكل آمن...'),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      // Dispatch Place Order Event after successful "payment"
      context.read<OrderBloc>().add(PlaceOrderEvent(
            totalAmount: _total,
            paymentMethod: _paymentMethod,
            itemsCount: widget.itemsCount,
            address: _addressController.text.trim(),
            phone: _phoneController.text.trim(),
          ));
    });
  }

  void _showSuccessDialog(String orderId, String? trackingId) {
    context.read<CartBloc>().add(ClearCartEvent());

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 60),
            ),
            const SizedBox(height: AppTheme.spaceLG),
            Text('تم الطلب بنجاح!', style: AppTheme.headingLarge),
            const SizedBox(height: AppTheme.spaceSM),
            Text('رقم الطلب: $orderId',
                style: AppTheme.bodySmall, textAlign: TextAlign.center),
            if (trackingId != null) ...[
              const SizedBox(height: 8),
              Text('رقم التتبع: $trackingId',
                  style: AppTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: AppTheme.spaceMD),
              InvoiceDownloadButton(trackingId: trackingId, orderId: orderId, totalAmount: _total),
            ],
            const SizedBox(height: AppTheme.spaceLG),
            AppButton(
              label: 'العودة للرئيسية',
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainShell()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderPlacedSuccess) {
          _showSuccessDialog(
              state.order.id, state.order.trackingId);
        } else if (state is OrderPlacedFailed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error),
          );
        } else if (state is OrderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text('إتمام الطلب')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('عنوان التوصيل',
                    style: AppTheme.headingMedium,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: AppTheme.spaceSM),
                AppTextField(
                  label: 'العنوان بالتفصيل',
                  controller: _addressController,
                  prefixIcon: Icons.location_on_outlined,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'يرجى إدخال العنوان' : null,
                ),
                const SizedBox(height: AppTheme.spaceMD),
                AppTextField(
                  label: 'رقم الهاتف',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'يرجى إدخال رقم الهاتف'
                      : null,
                ),

                const SizedBox(height: AppTheme.spaceXL),
                Text('طريقة الدفع',
                    style: AppTheme.headingMedium,
                    textDirection: TextDirection.rtl),
                const SizedBox(height: AppTheme.spaceSM),

                // Cash on delivery
                _PaymentOption(
                  label: 'الدفع عند الاستلام',
                  icon: Icons.money_rounded,
                  iconColor: AppTheme.success,
                  value: 'cash',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Wallet
                _PaymentOption(
                  label: 'المحفظة الإلكترونية',
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: AppTheme.primary,
                  value: 'wallet',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Card
                _PaymentOption(
                  label: 'البطاقة الائتمانية',
                  icon: Icons.credit_card_rounded,
                  iconColor: AppTheme.info,
                  value: 'card',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                ),

                const SizedBox(height: AppTheme.spaceLG),

                // Promo Code
                PromoCodeWidget(
                  onApplied: (discount) {
                    setState(() => _discountPercent = discount);
                  },
                ),

                const SizedBox(height: AppTheme.spaceLG),

                // Order Summary
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceLG),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    boxShadow: AppTheme.shadowSM,
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'المجموع الفرعي', value: '${_subtotal.toStringAsFixed(0)} \$'),
                      const SizedBox(height: 8),
                      _SummaryRow(label: 'رسوم التوصيل', value: '${_delivery.toStringAsFixed(0)} \$'),
                      if (_discountPercent > 0) ...[
                        const SizedBox(height: 8),
                        _SummaryRow(
                            label: 'خصم ${_discountPercent.toStringAsFixed(0)}%',
                            value: '- ${_discount.toStringAsFixed(0)} \$',
                            valueColor: AppTheme.success),
                      ],
                      const Divider(height: 32),
                      _SummaryRow(
                          label: 'الإجمالي',
                          value: '${_total.toStringAsFixed(0)} \$',
                          isBold: true),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spaceXL),

                BlocBuilder<OrderBloc, OrderState>(
                  builder: (context, state) {
                    return AppButton(
                      label: 'تأكيد الطلب',
                      loading: state is OrderLoading,
                      onPressed: _submitOrder,
                    );
                  },
                ),

                const SizedBox(height: AppTheme.spaceXXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String groupValue;
  final void Function(String?) onChanged;

  const _PaymentOption({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(
          color: selected ? AppTheme.primary : AppTheme.divider,
          width: 1.5,
        ),
      ),
      child: RadioListTile<String>(
        title: Text(label, style: AppTheme.bodyLarge),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: AppTheme.primary,
        secondary: Icon(icon, color: iconColor),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold ? AppTheme.headingMedium : AppTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(value,
            style: style.copyWith(
                color: valueColor,
                fontWeight: isBold ? FontWeight.bold : null)),
        Text(label, style: style),
      ],
    );
  }
}
