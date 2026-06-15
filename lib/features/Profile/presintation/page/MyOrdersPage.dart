import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppErrorWidget.dart';
import 'package:versomarket/core/widgets/AppLoading.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderBloc.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderEvent.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderState.dart';
import 'package:versomarket/features/Order/presentation/widget/InvoiceDownloadButton.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(LoadMyOrdersEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('طلباتي')),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading || state is OrderInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrderError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () =>
                  context.read<OrderBloc>().add(LoadMyOrdersEvent()),
            );
          }

          if (state is OrdersLoaded) {
            final orders = state.orders;

            if (orders.isEmpty) {
              return const AppEmptyWidget(
                title: 'لا توجد طلبات سابقة',
                subtitle: 'لم تقم بإجراء أي طلب حتى الآن',
                svgPath: 'assets/svg/no_order.svg',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              itemCount: orders.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppTheme.spaceMD),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(order: order);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  const _OrderCard({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case 'تم التوصيل':
      case 'مكتمل':
        return AppTheme.success;
      case 'قيد المعالجة':
      case 'جديد':
        return AppTheme.warning;
      case 'مرفوض':
      case 'ملغي':
        return AppTheme.error;
      case 'قيد الشحن':
        return AppTheme.info;
      default:
        return AppTheme.textSecondary;
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'تم التوصيل':
      case 'مكتمل':
        return AppTheme.successLight;
      case 'قيد المعالجة':
      case 'جديد':
        return AppTheme.warningLight;
      case 'مرفوض':
      case 'ملغي':
        return AppTheme.errorLight;
      case 'قيد الشحن':
        return AppTheme.infoLight;
      default:
        return AppTheme.surfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);
    final statusBg = _statusBg(order.status);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Order ID + Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  order.status,
                  style: AppTheme.caption.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'طلب #${order.id}',
                style: AppTheme.headingSmall,
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spaceMD),

          // Info rows
          _InfoRow(label: 'التاريخ', value: order.date),
          const SizedBox(height: 6),
          _InfoRow(
              label: 'عدد المنتجات',
              value: '${order.itemsCount} قطعة'),

          if (order.shippingAddress != null &&
              order.shippingAddress!.isNotEmpty) ...[
            const SizedBox(height: 6),
            _InfoRow(label: 'عنوان التوصيل', value: order.shippingAddress!),
          ],

          if (order.paymentMethod != null &&
              order.paymentMethod!.isNotEmpty) ...[
            const SizedBox(height: 6),
            _InfoRow(
              label: 'طريقة الدفع',
              value: _paymentLabel(order.paymentMethod!),
            ),
          ],

          if (order.trackingId != null && order.trackingId!.isNotEmpty) ...[
            const SizedBox(height: 6),
            _InfoRow(label: 'رقم التتبع', value: order.trackingId!),
          ],

          const Divider(height: 32),

          // Total + Invoice
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (order.trackingId != null && order.trackingId!.isNotEmpty)
                InvoiceDownloadButton(trackingId: order.trackingId!, orderId: order.id.toString(), totalAmount: double.tryParse(order.total.toString()) ?? 0.0),
              Row(
                children: [
                  Text(
                    '${order.total.toStringAsFixed(0)} \$',
                    style: AppTheme.priceMedium,
                  ),
                  const SizedBox(width: 8),
                  Text('الإجمالي', style: AppTheme.headingMedium),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _paymentLabel(String method) {
    switch (method) {
      case 'cash':
        return 'الدفع عند الاستلام';
      case 'wallet':
        return 'المحفظة الإلكترونية';
      case 'card':
        return 'بطاقة ائتمانية';
      default:
        return method;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            value,
            style: AppTheme.bodyMedium
                .copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.left,
          ),
        ),
        const SizedBox(width: 16),
        Text(label, style: AppTheme.bodyMedium),
      ],
    );
  }
}
