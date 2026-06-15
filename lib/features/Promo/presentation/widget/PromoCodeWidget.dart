import 'package:flutter/material.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/features/Promo/data/datasources/PromoRemoteDataSource.dart';
import 'package:versomarket/injection_container.dart';

class PromoCodeWidget extends StatefulWidget {
  final void Function(double discountPercent)? onApplied;

  const PromoCodeWidget({super.key, this.onApplied});

  @override
  State<PromoCodeWidget> createState() => _PromoCodeWidgetState();
}

class _PromoCodeWidgetState extends State<PromoCodeWidget> {
  final _codeController = TextEditingController();
  bool _loading = false;
  PromoResult? _result;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() {
      _loading = true;
      _result = null;
    });
    try {
      final result = await sl<PromoRemoteDataSource>().validatePromo(code);
      setState(() => _result = result);
      if (result.isValid && widget.onApplied != null) {
        widget.onApplied!(result.discountPercent);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'تم تطبيق خصم ${result.discountPercent.toStringAsFixed(0)}%!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _result = PromoResult(
            isValid: false,
            discountPercent: 0,
            message: 'تعذّر التحقق من الكود',
          ));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('كود الخصم',
              style: AppTheme.bodyLarge
                  .copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.right),
          const SizedBox(height: AppTheme.spaceSM),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _loading ? null : _validate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppTheme.radiusMD),
                        bottomLeft: Radius.circular(AppTheme.radiusMD),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spaceMD),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('تطبيق'),
                ),
              ),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _codeController,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      letterSpacing: 2, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: 'FASHION2026',
                    hintTextDirection: TextDirection.ltr,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(AppTheme.radiusMD),
                        bottomRight: Radius.circular(AppTheme.radiusMD),
                      ),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(AppTheme.radiusMD),
                        bottomRight: Radius.circular(AppTheme.radiusMD),
                      ),
                      borderSide: BorderSide(color: AppTheme.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_result != null) ...[
            const SizedBox(height: AppTheme.spaceSM),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _result!.isValid
                      ? '✅ ${_result!.message ?? 'كود صحيح! خصم ${_result!.discountPercent.toStringAsFixed(0)}%'}'
                      : '❌ ${_result!.message ?? 'كود غير صالح'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: _result!.isValid ? Colors.green : AppTheme.error,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
