import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppErrorWidget.dart';
import 'package:versomarket/core/widgets/AppLoading.dart';
import 'package:versomarket/features/Product/presintation/Widget/ProductCard.dart';

import '../../../../injection_container.dart';
import '../manager/Product_bloc.dart';

class Product extends StatefulWidget {
  final String initialSearchQuery;
  const Product({super.key, this.initialSearchQuery = ''});

  @override
  State<Product> createState() => _ProductPageState();
}

class _ProductPageState extends State<Product> {
  late final TextEditingController _searchController;
  late String _searchQuery;
  bool _isListView = false; // Toggle state

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialSearchQuery.toLowerCase();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<Product_bloc>()..add(GetAllProduct()),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('المنتجات'),
          actions: [
            IconButton(
              icon: Icon(_isListView ? Icons.grid_view_rounded : Icons.view_list_rounded),
              tooltip: _isListView ? 'عرض كشبكة' : 'عرض كقائمة',
              onPressed: () {
                setState(() {
                  _isListView = !_isListView;
                });
              },
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: TextField(
                  controller: _searchController,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.white),
                  decoration: InputDecoration(
                    hintText: 'ابحث...',
                    hintStyle: AppTheme.bodyMedium
                        .copyWith(color: AppTheme.white.withOpacity(0.7)),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: Colors.white70, size: 20),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                ),
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () async {
            context.read<Product_bloc>().add(GetAllProduct());
            await Future.delayed(const Duration(milliseconds: 1000));
          },
          child: BlocConsumer<Product_bloc, ProductState>(
            listener: (context, state) {
              if (state is ProductError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage),
                    backgroundColor: AppTheme.error,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is ProductLoading || state is ProductInitial) {
                return GridView.builder(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: AppTheme.spaceMD,
                    mainAxisSpacing: AppTheme.spaceMD,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => const ProductCardShimmer(),
                );
              }

              if (state is ProductILoaded) {
                final filtered = _searchQuery.isEmpty
                    ? state.productModel
                    : state.productModel
                        .where((p) => (p.name?.toString().toLowerCase() ?? '')
                            .contains(_searchQuery))
                        .toList();

                if (filtered.isEmpty) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: const AppEmptyWidget(
                        title: 'لا توجد نتائج',
                        subtitle: 'جرب البحث بكلمة أخرى',
                        svgPath: 'assets/svg/no_product.svg',
                      ),
                    ),
                  );
                }

                if (_isListView) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppTheme.spaceMD),
                    itemBuilder: (context, index) =>
                        ProductCard(productModel: filtered[index], isListView: true),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: AppTheme.spaceMD,
                    mainAxisSpacing: AppTheme.spaceMD,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      ProductCard(productModel: filtered[index], isListView: false),
                );
              }

              if (state is ProductError) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: AppErrorWidget(
                      message: state.errorMessage,
                      onRetry: () {
                        context.read<Product_bloc>().add(GetAllProduct());
                      },
                    ),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
