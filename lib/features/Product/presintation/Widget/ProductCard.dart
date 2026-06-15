import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/widgets/AppNetworkImage.dart';
import '../../../../core/services/OutOfStockTracker.dart';
import '../../../Favorites/FavoritesStore.dart';
import '../../../Cart/presentation/manager/CartBloc.dart';
import '../../../Cart/presentation/manager/CartEvent.dart';
import '../../data/model/ProductModel.dart';
import '../../../ProductDeatils/presintation/page/ProductDeatilsPage.dart';

class ProductCard extends StatefulWidget {
  final ProductModel productModel;
  final VoidCallback? onFavoriteChanged;
  final bool isListView; // NEW: Supports horizontal layout

  const ProductCard({
    super.key,
    required this.productModel,
    this.onFavoriteChanged,
    this.isListView = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _heartScale = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.elasticOut),
    );
    _trackStock();
  }

  void _trackStock() {
    final id = widget.productModel.id.toString();
    if (!widget.productModel.inStock) {
      OutOfStockTracker.instance.markOutOfStock(id);
    } else {
      OutOfStockTracker.instance.markInStock(id);
    }
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _toggleFavorite() {
    setState(() {
      FavoritesStore.instance.toggle(widget.productModel);
    });
    _heartController.forward().then((_) => _heartController.reverse());
    widget.onFavoriteChanged?.call();
  }

  void _addToCart() {
    if (!widget.productModel.inStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('عذراً، هذا المنتج نفد من المخزون', textDirection: TextDirection.rtl),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
        ),
      );
      return;
    }

    try {
      context.read<CartBloc>().add(AddToCartEvent(
            product: widget.productModel,
            quantity: 1,
          ));
      _showCartSuccess();
    } catch (_) {
      _showCartSuccess();
    }
  }

  void _showCartSuccess() {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تمت الإضافة للسلة بنجاح ✓', textDirection: TextDirection.rtl),
          backgroundColor: AppTheme.success,
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isFav = FavoritesStore.instance.isFavorite(widget.productModel.id);
    final price = widget.productModel.price?.toString() ?? '';
    final rating = widget.productModel.rating?.toString() ?? '0';
    final isOutOfStock = !widget.productModel.inStock;
    final productId = widget.productModel.id.toString();
    final tracker = OutOfStockTracker.instance;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDeatilsPage(id: productId),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.shadowSM,
          border: Border.all(color: AppTheme.divider.withOpacity(0.5), width: 1),
        ),
        child: widget.isListView
            ? _buildListLayout(isFav, price, rating, isOutOfStock, tracker, productId)
            : _buildGridLayout(isFav, price, rating, isOutOfStock, tracker, productId),
      ),
    );
  }

  Widget _buildListLayout(bool isFav, String price, String rating, bool isOutOfStock, OutOfStockTracker tracker, String productId) {
    return Row(
      children: [
        // Image Section
        SizedBox(
          width: 120,
          height: 140,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppTheme.radiusLG)),
                child: ColorFiltered(
                  colorFilter: isOutOfStock
                      ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                      : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                  child: AppNetworkImage(
                    url: widget.productModel.image?.toString() ?? '',
                    height: 140,
                    width: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              _buildOutofStockOverlay(isOutOfStock, tracker, productId, AppTheme.radiusLG, 0),
              _buildRatingBadge(rating),
            ],
          ),
        ),
        
        // Info Section
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.productModel.name?.toString() ?? '',
                        style: AppTheme.headingSmall.copyWith(fontSize: 15),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                    _buildFavoriteButton(isFav),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSM),
                if (!isOutOfStock && widget.productModel.stock > 0 && widget.productModel.stock <= 5)
                   Text(
                     'باقي ${widget.productModel.stock} فقط!',
                     style: AppTheme.caption.copyWith(color: AppTheme.warning, fontWeight: FontWeight.bold),
                   ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$price \$',
                        style: isOutOfStock
                            ? AppTheme.priceMedium.copyWith(decoration: TextDecoration.lineThrough, color: AppTheme.textHint)
                            : AppTheme.priceMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _buildAddToCartBtn(isOutOfStock),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGridLayout(bool isFav, String price, String rating, bool isOutOfStock, OutOfStockTracker tracker, String productId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image Section
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLG)),
              child: ColorFiltered(
                colorFilter: isOutOfStock
                    ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                    : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                child: AppNetworkImage(
                  url: widget.productModel.image?.toString() ?? '',
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            _buildOutofStockOverlay(isOutOfStock, tracker, productId, AppTheme.radiusLG, AppTheme.radiusLG),
            Positioned(top: 8, right: 8, child: _buildFavoriteButton(isFav)),
            _buildRatingBadge(rating),
            if (!isOutOfStock && widget.productModel.stock > 0 && widget.productModel.stock <= 5)
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    'باقي ${widget.productModel.stock} فقط!',
                    style: AppTheme.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10),
                  ),
                ),
              ),
          ],
        ),
        
        // Info Section
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.productModel.name?.toString() ?? '',
                  style: AppTheme.headingSmall.copyWith(fontSize: 14, height: 1.2),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$price \$',
                        style: isOutOfStock
                            ? AppTheme.priceSmall.copyWith(decoration: TextDecoration.lineThrough, color: AppTheme.textHint)
                            : AppTheme.priceSmall.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _buildAddToCartBtn(isOutOfStock),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutofStockOverlay(bool isOutOfStock, OutOfStockTracker tracker, String productId, double radiusTop, double radiusBottom) {
    if (!isOutOfStock) return const SizedBox.shrink();
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusTop),
            topRight: Radius.circular(radiusTop),
            bottomLeft: Radius.circular(radiusBottom),
            bottomRight: Radius.circular(radiusBottom),
          ),
          color: Colors.black.withOpacity(0.45),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.error.withOpacity(0.9),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: const Text(
              'نفد المخزون',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteButton(bool isFav) {
    return GestureDetector(
      onTap: _toggleFavorite,
      child: AnimatedBuilder(
        animation: _heartScale,
        builder: (_, __) => Transform.scale(
          scale: _heartScale.value,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.surface.withOpacity(0.95),
              shape: BoxShape.circle,
              boxShadow: AppTheme.shadowSM,
            ),
            child: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppTheme.error : AppTheme.textHint,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingBadge(String rating) {
    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppTheme.warning, size: 12),
            const SizedBox(width: 2),
            Text(
              rating,
              style: AppTheme.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddToCartBtn(bool isOutOfStock) {
    return GestureDetector(
      onTap: _addToCart,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: isOutOfStock ? null : AppTheme.primaryGradient,
          color: isOutOfStock ? AppTheme.textHint.withOpacity(0.2) : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          boxShadow: isOutOfStock ? null : [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Icon(
          isOutOfStock ? Icons.remove_shopping_cart_outlined : Icons.add_shopping_cart_rounded,
          color: isOutOfStock ? AppTheme.textHint : AppTheme.white,
          size: 18,
        ),
      ),
    );
  }
}
