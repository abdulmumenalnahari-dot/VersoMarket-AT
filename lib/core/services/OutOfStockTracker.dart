import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks when products went out of stock.
/// Products that went out of stock more than 3 hours ago are hidden.
class OutOfStockTracker {
  static const _key = 'out_of_stock_timestamps';
  static const _hideAfterHours = 3;

  static OutOfStockTracker? _instance;
  static OutOfStockTracker get instance {
    _instance ??= OutOfStockTracker._();
    return _instance!;
  }

  OutOfStockTracker._();

  /// Map of productId -> timestamp when it went out of stock (ms since epoch)
  Map<String, int> _timestamps = {};

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _timestamps = decoded.map((k, v) => MapEntry(k, v as int));
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_timestamps));
  }

  /// Call this when a product is detected as out of stock.
  /// Records the timestamp if not already recorded.
  Future<void> markOutOfStock(String productId) async {
    if (!_timestamps.containsKey(productId)) {
      _timestamps[productId] = DateTime.now().millisecondsSinceEpoch;
      await _save();
    }
  }

  /// Call this when a product comes back in stock.
  Future<void> markInStock(String productId) async {
    if (_timestamps.containsKey(productId)) {
      _timestamps.remove(productId);
      await _save();
    }
  }

  /// Returns true if the product should be HIDDEN (out of stock for > 3 hours).
  bool shouldHide(String productId) {
    final ts = _timestamps[productId];
    if (ts == null) return false;
    final elapsed = DateTime.now().millisecondsSinceEpoch - ts;
    return elapsed > (_hideAfterHours * 60 * 60 * 1000);
  }

  /// Returns true if the product is out of stock but still within the 3-hour window.
  bool isOutOfStockButVisible(String productId) {
    final ts = _timestamps[productId];
    if (ts == null) return false;
    final elapsed = DateTime.now().millisecondsSinceEpoch - ts;
    return elapsed <= (_hideAfterHours * 60 * 60 * 1000);
  }

  /// Returns the remaining time in minutes before the product gets hidden.
  int remainingMinutes(String productId) {
    final ts = _timestamps[productId];
    if (ts == null) return 0;
    final elapsed = DateTime.now().millisecondsSinceEpoch - ts;
    final totalMs = _hideAfterHours * 60 * 60 * 1000;
    final remaining = totalMs - elapsed;
    return remaining > 0 ? (remaining / 60000).ceil() : 0;
  }
}
