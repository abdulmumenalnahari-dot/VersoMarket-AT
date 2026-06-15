import 'package:flutter/material.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/features/Order/presentation/utils/InvoiceGenerator.dart';

/// A button that generates and prints the invoice PDF locally.
class InvoiceDownloadButton extends StatefulWidget {
  final String trackingId;
  final String orderId;
  final double totalAmount;

  const InvoiceDownloadButton({
    super.key,
    required this.trackingId,
    required this.orderId,
    required this.totalAmount,
  });

  @override
  State<InvoiceDownloadButton> createState() => _InvoiceDownloadButtonState();
}

class _InvoiceDownloadButtonState extends State<InvoiceDownloadButton> {
  bool _isGenerating = false;

  void _printInvoice(BuildContext context) async {
    setState(() => _isGenerating = true);
    try {
      await InvoiceGenerator.generateAndPrintInvoice(
        trackingId: widget.trackingId,
        orderId: widget.orderId,
        totalAmount: widget.totalAmount,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء طباعة الفاتورة: $e'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _isGenerating ? null : () => _printInvoice(context),
      icon: _isGenerating
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
            )
          : const Icon(Icons.print_rounded),
      label: Text(_isGenerating ? 'جاري التحضير...' : 'طباعة الفاتورة'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primary,
        side: const BorderSide(color: AppTheme.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        ),
        padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceLG, vertical: AppTheme.spaceSM),
      ),
    );
  }
}
