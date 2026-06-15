import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/widgets/AppErrorWidget.dart';
import '../../../../core/widgets/AppLoading.dart';
import '../../../../core/widgets/AppNetworkImage.dart';
import '../../../../injection_container.dart';
import '../../../Cart/presentation/manager/CartBloc.dart';
import '../../../Cart/presentation/manager/CartEvent.dart';
import '../../../Cart/presentation/manager/CartState.dart';
import '../../../Favorites/FavoritesStore.dart';
import '../../../Product/data/model/ProductModel.dart';
import '../../../Product/presintation/Widget/ProductCard.dart';
import '../../../Product/presintation/manager/Product_bloc.dart';
import '../../../Reviews/presentation/widget/AddReviewWidget.dart';
import '../manager/ProductDeatils_bloc.dart';

class ProductDeatilsPage extends StatefulWidget {
  final String id;

  const ProductDeatilsPage({super.key, required this.id});

  @override
  State<ProductDeatilsPage> createState() => _ProductDeatilsPageState();
}

class _ProductDeatilsPageState extends State<ProductDeatilsPage> {
  int _quantity = 1;
  String? _selectedSize;
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ProductDeatils_bloc>()
            ..add(GetAllProductDeatils(id: widget.id)),
        ),
        BlocProvider(
          create: (_) => sl<Product_bloc>()..add(GetAllProduct()),
        ),
      ],
      child: BlocBuilder<ProductDeatils_bloc, ProductDeatilsState>(
        builder: (context, state) {
          if (state is ProductDeatilsLoading ||
              state is ProductDeatilsInitial) {
            return const Scaffold(
                backgroundColor: AppTheme.background,
                body: AppLoading(message: 'جاري التحميل...'));
          }

          if (state is ProductDeatilsError) {
            return Scaffold(
              appBar: AppBar(title: const Text('تفاصيل المنتج')),
              body: AppErrorWidget(
                message: state.errorMessage,
                onRetry: () {
                  context
                      .read<ProductDeatils_bloc>()
                      .add(GetAllProductDeatils(id: widget.id));
                  context.read<Product_bloc>().add(GetAllProduct());
                },
              ),
            );
          }

          if (state is ProductDeatilsILoaded) {
            final p = state.productDeatilsModel;
            final rating = double.tryParse(p.rating?.toString() ?? '0') ?? 0.0;
            final reviews = p.reviews?.toString() ?? '0';
            final inStock = p.inStock != false;
            final sizes = p.sizes is List ? (p.sizes as List) : <dynamic>[];
            final imagesList = (p.images is List && (p.images as List).isNotEmpty)
                ? (p.images as List)
                : [p.image];

            return Scaffold(
              backgroundColor: AppTheme.background,
              bottomNavigationBar: _buildStickyBottomBar(context, p, inStock, sizes),
              body: RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: () async {
                  context
                      .read<ProductDeatils_bloc>()
                      .add(GetAllProductDeatils(id: widget.id, forceRefresh: true));
                  context.read<Product_bloc>().add(GetAllProduct());
                  await Future.delayed(const Duration(milliseconds: 1000));
                },
                child: CustomScrollView(
                  slivers: [
                    // ─── Image App Bar ───
                    SliverAppBar(
                      expandedHeight: 450,
                      pinned: true,
                      backgroundColor: AppTheme.surface,
                      foregroundColor: AppTheme.textPrimary,
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.share_outlined),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text:
                                    'تفقد ${p.name} على VersoMarket بسعر ${p.price} \$'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ رابط المنتج'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: imagesList.length,
                              onPageChanged: (idx) {
                                setState(() {
                                  _currentImageIndex = idx;
                                });
                              },
                              itemBuilder: (context, index) {
                                return AppNetworkImage(
                                  url: imagesList[index]?.toString() ?? '',
                                  width: double.infinity,
                                  height: 450,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                            // Gradient overlay for better top bar visibility
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 100,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.4),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Image indicators
                            if (imagesList.length > 1)
                              Positioned(
                                bottom: 20,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(imagesList.length, (index) {
                                    final isActive = _currentImageIndex == index;
                                    return AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      width: isActive ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: isActive ? AppTheme.primary : Colors.white70,
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 4,
                                          )
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            if (!inStock)
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black54,
                                  alignment: Alignment.center,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.error,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text('نفد المخزون',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ),
                            Positioned(
                              top: MediaQuery.of(context).padding.top + 8,
                              right: 16,
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface.withOpacity(0.9),
                                    shape: BoxShape.circle,
                                    boxShadow: AppTheme.shadowSM,
                                  ),
                                  child: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ─── Content ───
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppTheme.spaceXL),
                            topRight: Radius.circular(AppTheme.spaceXL),
                          ),
                        ),
                        padding: const EdgeInsets.all(AppTheme.spaceXL),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _FavoriteButton(product: p),
                                Expanded(
                                  child: Text(
                                    p.name?.toString() ?? '',
                                    style: AppTheme.headingLarge,
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppTheme.spaceMD),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: inStock
                                        ? AppTheme.successLight
                                        : AppTheme.errorLight,
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusFull),
                                  ),
                                  child: Text(
                                    inStock ? '✓ متوفر' : '✗ نفد المخزون',
                                    style: AppTheme.caption.copyWith(
                                      color: inStock
                                          ? AppTheme.success
                                          : AppTheme.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text('\$',
                                        style: AppTheme.bodyMedium
                                            .copyWith(color: AppTheme.primary)),
                                    const SizedBox(width: 4),
                                    Text(p.price?.toString() ?? '0',
                                        style: AppTheme.priceLarge),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: AppTheme.spaceMD),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('($reviews تقييم)',
                                    style: AppTheme.bodySmall),
                                const SizedBox(width: 8),
                                ...List.generate(5, (i) {
                                  final filled = i < rating;
                                  return Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : (i < rating + 0.5)
                                            ? Icons.star_half_rounded
                                            : Icons.star_outline_rounded,
                                    color: AppTheme.warning,
                                    size: 20,
                                  );
                                }),
                              ],
                            ),

                            if (sizes.isNotEmpty) ...[
                              const Divider(height: AppTheme.spaceXL),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text('الحجم',
                                    style: AppTheme.headingSmall,
                                    textDirection: TextDirection.rtl),
                              ),
                              const SizedBox(height: AppTheme.spaceMD),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: sizes.map((size) {
                                    final s = size.toString();
                                    final isSelected = _selectedSize == s;
                                    return GestureDetector(
                                      onTap: () =>
                                          setState(() => _selectedSize = s),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppTheme.primary
                                              : AppTheme.surfaceVariant,
                                          borderRadius: BorderRadius.circular(
                                              AppTheme.radiusMD),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppTheme.primary
                                                : AppTheme.divider,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          s,
                                          style: AppTheme.bodyMedium.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],

                            const Divider(height: AppTheme.spaceXL),

                            Text('وصف المنتج',
                                style: AppTheme.headingSmall,
                                textDirection: TextDirection.rtl),
                            const SizedBox(height: AppTheme.spaceSM),
                            Text(
                              p.description?.toString() ?? 'لا يوجد وصف',
                              style: AppTheme.bodyMedium,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                            ),

                            const SizedBox(height: AppTheme.spaceXL),

                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                // ...

                                decoration: BoxDecoration(
                                  color: AppTheme.primarySurface,
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusFull),
                                ),
                                child: Text(
                                  p.category?.toString() ?? '',
                                  style: AppTheme.caption.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: AppTheme.spaceXXL),

                            // ─── Suggestions Section ───
                            _buildSuggestions(p.category?.toString() ?? '', widget.id),

                            const SizedBox(height: AppTheme.spaceXXL),

                            // ─── Reviews Section ───
                            const Divider(height: AppTheme.spaceXL),
                            Text('تقييمات العملاء',
                                style: AppTheme.headingSmall,
                                textDirection: TextDirection.rtl),
                            const SizedBox(height: AppTheme.spaceMD),
                            _buildMockReviews(),
                            const SizedBox(height: AppTheme.spaceLG),
                            Text('أضف تقييمك',
                                style: AppTheme.headingSmall,
                                textDirection: TextDirection.rtl),
                            const SizedBox(height: AppTheme.spaceMD),
                            AddReviewWidget(
                              productId: int.tryParse(widget.id) ?? 0,
                            ),
                            const SizedBox(height: 100), // padding for bottom bar
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStickyBottomBar(BuildContext context, dynamic p, bool inStock, List<dynamic> sizes) {
    return Container(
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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXL)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (inStock)
              Expanded(
                child: BlocBuilder<CartBloc, CartState>(
                  builder: (context, cartState) {
                    return ElevatedButton(
                      onPressed: () {
                        if (sizes.isNotEmpty && _selectedSize == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يرجى اختيار الحجم أولاً', textAlign: TextAlign.right),
                              backgroundColor: AppTheme.error,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        context.read<CartBloc>().add(
                              AddToCartEvent(
                                product: ProductModel(
                                  id: p.id,
                                  name: p.name,
                                  price: p.price,
                                  image: p.image,
                                  description: p.description,
                                  category: p.category,
                                  rating: p.rating,
                                  reviews: p.reviews,
                                ),
                                quantity: _quantity,
                              ),
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تمت إضافة $_quantity قطعة للسلة ✓'),
                            backgroundColor: AppTheme.success,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
                        textStyle: AppTheme.labelLarge,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 20),
                          SizedBox(width: 8),
                          Text('إضافة للسلة'),
                        ],
                      ),
                    );
                  },
                ),
              )
            else
              Expanded(
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.divider,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
                  ),
                  child: const Text('نفد المخزون', style: TextStyle(color: AppTheme.textHint)),
                ),
              ),
            const SizedBox(width: AppTheme.spaceMD),
            if (inStock)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.divider, width: 1.5),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_rounded),
                      onPressed: () {
                        if (_quantity > 1) {
                          setState(() => _quantity--);
                        }
                      },
                      color: AppTheme.textPrimary,
                      iconSize: 20,
                    ),
                    Text('$_quantity', style: AppTheme.headingSmall),
                    IconButton(
                      icon: const Icon(Icons.add_rounded),
                      onPressed: () => setState(() => _quantity++),
                      color: AppTheme.primary,
                      iconSize: 20,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions(String category, String currentId) {
    return BlocBuilder<Product_bloc, ProductState>(
      builder: (context, state) {
        if (state is ProductILoaded) {
          final allProducts = state.productModel;
          final similar = allProducts
              .where((p) => p.category == category && p.id.toString() != currentId)
              .take(6)
              .toList();
          final others = allProducts
              .where((p) => p.category != category && p.id.toString() != currentId)
              .take(6)
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (similar.isNotEmpty) ...[
                const Divider(height: AppTheme.spaceXL),
                Text('منتجات مشابهة', style: AppTheme.headingMedium, textDirection: TextDirection.rtl),
                const SizedBox(height: AppTheme.spaceMD),
                SizedBox(
                  height: 250,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    reverse: true, // RTL
                    itemCount: similar.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 160,
                        child: ProductCard(productModel: similar[index], isListView: false),
                      );
                    },
                  ),
                ),
              ],
              if (others.isNotEmpty) ...[
                const SizedBox(height: AppTheme.spaceXL),
                Text('قد يعجبك أيضاً', style: AppTheme.headingMedium, textDirection: TextDirection.rtl),
                const SizedBox(height: AppTheme.spaceMD),
                SizedBox(
                  height: 250,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    itemCount: others.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 160,
                        child: ProductCard(productModel: others[index], isListView: false),
                      );
                    },
                  ),
                ),
              ]
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildMockReviews() {
    // Placeholder UI for reviews since API only supports Adding right now
    return Column(
      children: [
        _mockReviewCard('أحمد محمد', 'منتج ممتاز جداً أنصح به وبشدة، الجودة خرافية!', 5, 'منذ يومين'),
        const SizedBox(height: 12),
        _mockReviewCard('سارة عبدالله', 'حجمه مناسب والتوصيل كان سريع.', 4, 'منذ أسبوع'),
        const SizedBox(height: 12),
        _mockReviewCard('خالد يوسف', 'جيد، لكن السعر مرتفع قليلاً.', 3, 'منذ شهر'),
      ],
    );
  }

  Widget _mockReviewCard(String name, String comment, int rating, String time) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(time, style: AppTheme.caption.copyWith(color: AppTheme.textHint)),
              Row(
                children: [
                  Text(name, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppTheme.primary,
                    child: Text(name[0], style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                color: AppTheme.warning,
                size: 16,
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(comment, style: AppTheme.bodyMedium, textAlign: TextAlign.right, textDirection: TextDirection.rtl),
        ],
      ),
    );
  }
}

// ─── Favorite Button ───
class _FavoriteButton extends StatefulWidget {
  final dynamic product;
  const _FavoriteButton({required this.product});

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scale = Tween<double>(begin: 1.0, end: 1.5)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFav = FavoritesStore.instance.isFavorite(widget.product.id);
    return GestureDetector(
      onTap: () {
        FavoritesStore.instance.toggle(ProductModel(
          id: widget.product.id,
          name: widget.product.name,
          price: widget.product.price,
          image: widget.product.image,
          description: widget.product.description,
          category: widget.product.category,
          rating: widget.product.rating,
          reviews: widget.product.reviews,
        ));
        _ctrl.forward().then((_) => _ctrl.reverse());
        setState(() {});
      },
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isFav ? AppTheme.errorLight : AppTheme.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppTheme.error : AppTheme.textHint,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
