import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

class FavoritesStore extends ChangeNotifier {
  static final FavoritesStore _instance = FavoritesStore._();
  FavoritesStore._();
  static FavoritesStore get instance => _instance;

  List<ProductModel> _items = [];
  List<ProductModel> get items => List.unmodifiable(_items);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('favorites_items');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      _items = jsonList.map((j) => ProductModel.fromJson(j)).toList();
      notifyListeners();
    }
  }

  /// Sync wishlist from Fieldwork API (call after login).
  Future<void> syncFromApi(FieldworkApiClient apiClient, int userId) async {
    try {
      final data = await apiClient.get(DataSourceURL.wishlist(userId));
      if (data == null) return;
      final List<dynamic> list = data is List
          ? data
          : (data['items'] as List<dynamic>? ?? []);

      final remoteItems = <ProductModel>[];
      for (final item in list) {
        final productJson = item['product'] as Map<String, dynamic>? ?? item;
        final normalised = {
          'id': productJson['id'] ?? productJson['core_product_id'],
          'name': productJson['name'] ?? productJson['title'] ?? '',
          'price': productJson['price'] ?? 0,
          'description': productJson['description'] ?? '',
          'image': productJson['image'] ?? productJson['imageUrl'] ?? '',
          'category': productJson['category'] ?? '',
          'rating': productJson['rating'] ?? 0,
        };
        remoteItems.add(ProductModel.fromJson(normalised));
      }

      // Merge: keep local items not in remote, add remote items
      for (final remote in remoteItems) {
        if (!_items.any((p) => p.id == remote.id)) {
          _items.add(remote);
        }
      }
      await _save();
    } catch (e) {
      print('[FavoritesStore] syncFromApi failed: $e');
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _items.map((i) => i.toJson()).toList();
    await prefs.setString('favorites_items', jsonEncode(jsonList));
    notifyListeners();
  }

  bool isFavorite(dynamic id) => _items.any((p) => p.id == id);

  void toggle(ProductModel product) {
    if (isFavorite(product.id)) {
      _items.removeWhere((p) => p.id == product.id);
    } else {
      _items.add(product);
    }
    _save();
  }
}
