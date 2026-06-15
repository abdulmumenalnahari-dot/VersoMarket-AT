import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppLoading.dart';
import 'package:versomarket/core/widgets/AppNetworkImage.dart';
import '../../../../injection_container.dart';
import '../../../Notifications/presentation/page/NotificationsPage.dart';
import '../../../Product/presintation/page/productsPage.dart';
import '../../../ProductDeatils/presintation/page/ProductDeatilsPage.dart';
import '../manager/Home_bloc.dart';
import '../../../Product/presintation/manager/Product_bloc.dart';
import '../../../Product/data/model/ProductModel.dart';

class homePage extends StatefulWidget {
  const homePage({super.key});

  @override
  State<homePage> createState() => _homePageState();
}

class _homePageState extends State<homePage> {
  final TextEditingController _searchController = TextEditingController();
  late Home_bloc _carouselBloc;
  late Home_bloc _categoriesBloc;
  late Home_bloc _featuredBloc;
  late Product_bloc _allProductsBloc;

  String? _selectedCategory;
  int _carouselIndex = 0;

  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName?.split(' ').first ?? 'مرحباً';
  }

  @override
  void initState() {
    super.initState();
    _carouselBloc = sl<Home_bloc>()..add(carouselEvent());
    _categoriesBloc = sl<Home_bloc>()..add(categoriesEvent());
    _featuredBloc = sl<Home_bloc>()..add(featuredProductsEvent());
    _allProductsBloc = sl<Product_bloc>()..add(GetAllProduct());
  }

  @override
  void dispose() {
    _carouselBloc.close();
    _categoriesBloc.close();
    _featuredBloc.close();
    _allProductsBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> _getBestSellingByCategory(List<ProductModel> products) {
    final Map<String, ProductModel> bestByCategory = {};
    for (var p in products) {
      final cat = p.category?.toString() ?? 'other';
      if (!bestByCategory.containsKey(cat)) {
        bestByCategory[cat] = p;
      } else {
        final currentBestRating = double.tryParse(bestByCategory[cat]!.rating?.toString() ?? '0') ?? 0;
        final pRating = double.tryParse(p.rating?.toString() ?? '0') ?? 0;
        if (pRating > currentBestRating) {
          bestByCategory[cat] = p;
        }
      }
    }
    return bestByCategory.values.toList();
  }

  Future<void> _onRefresh() async {
    _carouselBloc.add(carouselEvent());
    _categoriesBloc.add(categoriesEvent());
    _featuredBloc.add(featuredProductsEvent());
    _allProductsBloc.add(GetAllProduct());
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: _onRefresh,
        child: CustomScrollView(
        slivers: [
          // ─── SliverAppBar ───
          SliverAppBar(
            expandedHeight: 130,
            floating: true,
            snap: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _NotificationBell(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'مرحباً 👋',
                                  style: AppTheme.bodySmall
                                      .copyWith(color: AppTheme.white.withOpacity(0.8)),
                                ),
                                Text(
                                  _userName,
                                  style: AppTheme.headingMedium
                                      .copyWith(color: AppTheme.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Search Bar ───
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      boxShadow: AppTheme.shadowSM,
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppTheme.textHint),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            decoration: InputDecoration(
                              hintText: 'ابحث عن منتج...',
                              hintStyle: AppTheme.bodyMedium
                                  .copyWith(color: AppTheme.textHint),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onSubmitted: (v) {
                              if (v.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          Product(initialSearchQuery: v)),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ─── Carousel ───
                BlocBuilder<Home_bloc, HomeState>(
                  bloc: _carouselBloc,
                  builder: (context, state) {
                    if (state is carouselLoaded && state.carouselModel.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            CarouselSlider(
                              options: CarouselOptions(
                                height: 180,
                                autoPlay: true,
                                autoPlayInterval: const Duration(seconds: 4),
                                autoPlayAnimationDuration:
                                    const Duration(milliseconds: 800),
                                autoPlayCurve: Curves.easeInOutCubic,
                                enlargeCenterPage: true,
                                scrollPhysics: const BouncingScrollPhysics(),
                                viewportFraction: 0.88,
                                onPageChanged: (i, _) =>
                                    setState(() => _carouselIndex = i),
                              ),
                              items: state.carouselModel.map((item) {
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppTheme.radiusLG),
                                    boxShadow: AppTheme.shadowMD,
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(AppTheme.radiusLG),
                                    child: Stack(
                                      children: [
                                        AppNetworkImage(
                                          url: item.image?.toString() ?? '',
                                          width: double.infinity,
                                          height: 180,
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned.fill(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withOpacity(0.4),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                state.carouselModel.length,
                                (i) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: _carouselIndex == i ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _carouselIndex == i
                                        ? AppTheme.primary
                                        : AppTheme.divider,
                                    borderRadius:
                                        BorderRadius.circular(AppTheme.radiusFull),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    if (state is carouselLoading || state is carouselInitial) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: AppShimmer(
                          width: double.infinity,
                          height: 180,
                          radius: AppTheme.radiusLG,
                        ),
                      );
                    }
                    if (state is carouselError) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppTheme.errorLight,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLG),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.signal_wifi_off_rounded,
                                  color: AppTheme.error),
                              const SizedBox(height: 8),
                              Text('تعذر تحميل الصور',
                                  style: AppTheme.bodySmall
                                      .copyWith(color: AppTheme.error)),
                              TextButton(
                                onPressed: () =>
                                    _carouselBloc.add(carouselEvent()),
                                child: const Text('إعادة المحاولة'),
                              )
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: AppTheme.spaceSM),

                // ─── Categories ───
                _SectionHeader(
                  title: 'التصنيفات',
                  onSeeAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Product()),
                  ),
                ),
                BlocBuilder<Home_bloc, HomeState>(
                  bloc: _categoriesBloc,
                  builder: (context, state) {
                    if (state is categoriesLoaded &&
                        state.categoriesModel.isNotEmpty) {
                      return SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.categoriesModel.length,
                          itemBuilder: (ctx, i) {
                            final cat = state.categoriesModel[i];
                            final catName = cat.name?.toString() ?? '';
                            final isSelected = _selectedCategory == catName;
                            return Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory =
                                        isSelected ? null : catName;
                                  });
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => Product(
                                          initialSearchQuery: isSelected
                                              ? ''
                                              : catName),
                                    ),
                                  );
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? AppTheme.primary
                                              : AppTheme.divider,
                                          width: isSelected ? 2.5 : 1.5,
                                        ),
                                        boxShadow: isSelected
                                            ? AppTheme.shadowMD
                                            : AppTheme.shadowSM,
                                      ),
                                      child: ClipOval(
                                        child: AppNetworkImage(
                                          url: cat.image?.toString() ?? '',
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 64,
                                      child: Text(
                                        catName,
                                        style: AppTheme.caption.copyWith(
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: isSelected
                                              ? AppTheme.primary
                                              : AppTheme.textPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    if (state is carouselLoading || state is carouselInitial) {
                      return SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: 5,
                          itemBuilder: (_, __) => Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Column(
                              children: [
                                AppShimmer(width: 60, height: 60, radius: 30),
                                const SizedBox(height: 6),
                                AppShimmer(width: 64, height: 12, radius: 4),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: AppTheme.spaceMD),

                // ─── Featured Products ───
                _SectionHeader(
                  title: 'المنتجات المميزة',
                  onSeeAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Product()),
                  ),
                ),
                BlocBuilder<Home_bloc, HomeState>(
                  bloc: _featuredBloc,
                  builder: (context, state) {
                    if (state is featuredProductsLoaded &&
                        state.productModel.isNotEmpty) {
                      return SizedBox(
                        height: 220,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.productModel.length,
                          itemBuilder: (ctx, i) {
                            final p = state.productModel[i];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDeatilsPage(
                                      id: p.id.toString()),
                                ),
                              ),
                              child: Container(
                                width: 155,
                                margin: const EdgeInsets.only(left: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusLG),
                                  boxShadow: AppTheme.shadowSM,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(AppTheme.radiusLG),
                                      ),
                                      child: Stack(
                                        children: [
                                          AppNetworkImage(
                                            url: p.image?.toString() ?? '',
                                            height: 130,
                                            width: 155,
                                            fit: BoxFit.cover,
                                          ),
                                          Positioned(
                                            bottom: 6,
                                            left: 6,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.black54,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                      Icons.star_rounded,
                                                      color: AppTheme.warning,
                                                      size: 12),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    p.rating?.toString() ?? '0',
                                                    style: AppTheme.caption
                                                        .copyWith(
                                                            color: Colors.white),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name?.toString() ?? '',
                                            style: AppTheme.bodyMedium.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textDirection: TextDirection.rtl,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${p.price} \$',
                                            style: AppTheme.priceMedium
                                                .copyWith(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    if (state is featuredProductsLoading ||
                        state is carouselInitial) {
                      return SizedBox(
                        height: 220,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: 4,
                          itemBuilder: (_, __) => Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: AppShimmer(
                              width: 155,
                              height: 220,
                              radius: AppTheme.radiusLG,
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: AppTheme.spaceLG),

                // ─── Best Selling by Category (Premium Section) ───
                _SectionHeader(
                  title: 'الأكثر مبيعاً',
                ),
                BlocBuilder<Product_bloc, ProductState>(
                  bloc: _allProductsBloc,
                  builder: (context, state) {
                    if (state is ProductILoaded && state.productModel.isNotEmpty) {
                      final bestSelling = _getBestSellingByCategory(state.productModel);
                      
                      return SizedBox(
                        height: 260,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: bestSelling.length,
                          itemBuilder: (context, index) {
                            final p = bestSelling[index];
                            final catName = p.category?.toString() ?? 'عام';
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDeatilsPage(id: p.id.toString()),
                                ),
                              ),
                              child: Container(
                                width: 200,
                                margin: const EdgeInsets.only(left: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                                  boxShadow: AppTheme.shadowMD,
                                ),
                                child: Stack(
                                  children: [
                                    // Full Background Image
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                                      child: AppNetworkImage(
                                        url: p.image?.toString() ?? '',
                                        width: 200,
                                        height: 260,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    // Dark Gradient Overlay for text readability
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.2),
                                              Colors.black.withOpacity(0.85),
                                            ],
                                            stops: const [0.0, 0.5, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Category Badge (Top Right)
                                    Positioned(
                                      top: 12,
                                      right: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                        ),
                                        child: Text(
                                          catName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Product Info (Bottom)
                                    Positioned(
                                      bottom: 16,
                                      left: 12,
                                      right: 12,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name?.toString() ?? '',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              height: 1.2,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textDirection: TextDirection.rtl,
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${p.price} \$',
                                                style: const TextStyle(
                                                  color: AppTheme.primaryLight,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star_rounded, color: AppTheme.warning, size: 16),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    p.rating?.toString() ?? '0',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    if (state is ProductLoading || state is ProductInitial) {
                      return SizedBox(
                        height: 260,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: 3,
                          itemBuilder: (_, __) => Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: AppShimmer(
                              width: 200,
                              height: 260,
                              radius: AppTheme.radiusXL,
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: AppTheme.spaceXXL),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

// ─── Notification Bell Widget ───
class _NotificationBell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationsPage()),
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.notifications_outlined,
            color: AppTheme.white, size: 24),
      ),
    );
  }
}

// ─── Section Header ───
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text(
                'عرض الكل',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Text(
            title,
            style: AppTheme.headingMedium,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }
}