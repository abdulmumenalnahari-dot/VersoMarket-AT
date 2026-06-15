import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:versomarket/features/Cart/data/models/CartItemModel.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCartItems();
  Future<void> saveCartItems(List<CartItemModel> items);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final SharedPreferences sharedPreferences;

  CartLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<CartItemModel>> getCartItems() async {
    final data = sharedPreferences.getString('CART_ITEMS_KEY');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((j) => CartItemModel.fromJson(j)).toList();
    }
    return [];
  }

  @override
  Future<void> saveCartItems(List<CartItemModel> items) async {
    final jsonList = items.map((i) => i.toJson()).toList();
    await sharedPreferences.setString('CART_ITEMS_KEY', jsonEncode(jsonList));
  }
}
