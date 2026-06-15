import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppButton.dart';
import 'package:versomarket/core/widgets/AppErrorWidget.dart';
import 'package:versomarket/core/widgets/AppNetworkImage.dart';
import 'package:versomarket/core/widgets/AppLoading.dart';
import 'package:versomarket/features/Cart/presintation/page/CheckoutPage.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartBloc.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartEvent.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartState.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('السلة'),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              if (state is CartLoaded && state.cart.items.isNotEmpty) {
                return TextButton(
                  onPressed: () {
                    context.read<CartBloc>().add(ClearCartEvent());
                  },
                  child: Text(
                    'مسح الكل',
                    style: AppTheme.bodyMedium.copyWith(color: AppTheme.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          context.read<CartBloc>().add(LoadCartEvent());
          await Future.delayed(const Duration(milliseconds: 1000));
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoading || state is CartInitial) {
              return const AppLoading(message: 'جاري تحميل السلة...');
            }

            if (state is CartError) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: AppErrorWidget(
                    message: state.message,
                    onRetry: () => context.read<CartBloc>().add(LoadCartEvent()),
                  ),
                ),
              );
            }

            if (state is CartLoaded) {
              final items = state.cart.items;
              final total = state.cart.totalPrice;

              if (items.isEmpty) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: const AppEmptyWidget(
                      title: 'سلة المشتريات فارغة',
                      subtitle: 'تصفح المنتجات وأضف ما يعجبك إلى السلة',
                      svgPath: 'assets/svg/no_product.svg',
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD, vertical: AppTheme.spaceLG),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppTheme.spaceMD),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final p = item.product;
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(color: AppTheme.divider.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              // Product Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                child: AppNetworkImage(
                                  url: p.image?.toString() ?? '',
                                  width: 85,
                                  height: 85,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMD),
                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name?.toString() ?? '',
                                      style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.textPrimary),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textDirection: TextDirection.rtl,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${p.price} \$',
                                      style: AppTheme.priceMedium,
                                    ),
                                  ],
                                ),
                              ),
                              // Quantity Controls
                              Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceVariant.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                ),
                                child: Column(
                                  children: [
                                    InkWell(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusFull)),
                                      onTap: () {
                                        context.read<CartBloc>().add(
                                          UpdateCartItemEvent(productId: p.id, quantity: item.quantity + 1),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppTheme.primarySurface,
                                        ),
                                        child: const Icon(Icons.add_rounded, size: 18, color: AppTheme.primary),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text(
                                        '${item.quantity}',
                                        style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTheme.radiusFull)),
                                      onTap: () {
                                        context.read<CartBloc>().add(
                                          UpdateCartItemEvent(productId: p.id, quantity: item.quantity - 1),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                        child: const Icon(Icons.remove_rounded, size: 18, color: AppTheme.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Checkout Bottom Bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(AppTheme.spaceXL, AppTheme.spaceLG, AppTheme.spaceXL, AppTheme.spaceXL),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, -10),
                        ),
                      ],
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusXL),
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('الإجمالي', style: AppTheme.headingMedium.copyWith(color: AppTheme.textSecondary)),
                              Text('${total.toStringAsFixed(2)} \$', style: AppTheme.priceLarge.copyWith(fontSize: 24)),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceLG),
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                              boxShadow: AppTheme.shadowPrimary,
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => CheckoutPage(totalAmount: total, itemsCount: items.length)),
                                );
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('إتمام الطلب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
