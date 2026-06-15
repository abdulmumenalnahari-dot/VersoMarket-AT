import 'package:shared_preferences/shared_preferences.dart';

import '../../dataProviders/local_data_provider.dart';
import '../../injection_container.dart';

cachedData({required key, required data}) async {
  try {
    final customer =
    await LocalDataProvider(sharedPreferences: sl<SharedPreferences>())
        .cacheData(key: key, data: data);
  } catch (e) {
    print(e);
  }
}

getCachedData(
    {required key,
      required retrievedDataType,
      required dynamic returnType}) async {
  try {
    return LocalDataProvider(sharedPreferences: sl<SharedPreferences>())
        .getCachedData(
        key: key,
        retrievedDataType: retrievedDataType,
        returnType: returnType);
  } catch (e) {
    print(e);
    return returnType;
  }
}

// ── Fieldwork API user ID helpers ─────────────────────────────────────────────

/// Returns the stored Fieldwork/T-Fashion API user ID (integer).
/// Defaults to 1 if not yet set (for anonymous/guest sessions).
Future<int> getCoreUserId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt('core_user_id') ?? 1;
}

/// Saves the Fieldwork/T-Fashion API user ID after login.
Future<void> saveCoreUserId(int id) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('core_user_id', id);
}

/// Clears the stored user ID (on logout).
Future<void> clearCoreUserId() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('core_user_id');
}
