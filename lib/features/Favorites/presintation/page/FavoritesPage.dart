import 'package:flutter/material.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/widgets/AppErrorWidget.dart';
import '../../../Product/presintation/Widget/ProductCard.dart';
import '../../FavoritesStore.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _searchQuery = '';
  bool _isListView = false;

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG)),
        title: const Text('مسح المفضلة',
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl),
        content: const Text('هل تريد حذف جميع المنتجات من المفضلة؟',
            textAlign: TextAlign.right, textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                for (final p in List.from(FavoritesStore.instance.items)) {
                  FavoritesStore.instance.toggle(p);
                }
              });
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                foregroundColor: Colors.white),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allFavorites = FavoritesStore.instance.items;
    final filtered = _searchQuery.isEmpty
        ? allFavorites
        : allFavorites
            .where((p) => (p.name?.toString().toLowerCase() ?? '')
                .contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('المفضلة'),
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
          if (allFavorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _confirmClearAll,
              tooltip: 'مسح الكل',
            ),
          const SizedBox(width: 8),
        ],
        bottom: allFavorites.isNotEmpty
            ? PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: TextField(
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: AppTheme.bodyMedium
                          .copyWith(color: AppTheme.white),
                      decoration: InputDecoration(
                        hintText: 'ابحث في المفضلة...',
                        hintStyle: AppTheme.bodyMedium
                            .copyWith(color: AppTheme.white.withOpacity(0.7)),
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: Colors.white70, size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 11, horizontal: 16),
                      ),
                      onChanged: (v) =>
                          setState(() => _searchQuery = v),
                    ),
                  ),
                ),
              )
            : null,
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          // Re-fetch logic if needed, or simply delay for UX
          await Future.delayed(const Duration(milliseconds: 800));
          setState(() {});
        },
        child: allFavorites.isEmpty
            ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: const AppEmptyWidget(
                    title: 'لا توجد منتجات في المفضلة',
                    subtitle: 'أضف منتجاتك المفضلة بالضغط على أيقونة القلب',
                    svgPath: 'assets/svg/no_wishlist.svg',
                  ),
                ),
              )
            : filtered.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: const AppEmptyWidget(
                        title: 'لا توجد نتائج',
                        subtitle: 'جرب البحث بكلمة أخرى',
                        icon: Icons.search_off_rounded,
                      ),
                    ),
                  )
                : _isListView
                    ? ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) => const SizedBox(height: AppTheme.spaceMD),
                        itemBuilder: (context, index) => ProductCard(
                          productModel: filtered[index],
                          isListView: true,
                          onFavoriteChanged: () => setState(() {}),
                        ),
                      )
                    : GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: AppTheme.spaceMD,
                          mainAxisSpacing: AppTheme.spaceMD,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => ProductCard(
                          productModel: filtered[index],
                          isListView: false,
                          onFavoriteChanged: () => setState(() {}),
                        ),
                      ),
      ),
    );
  }
}
