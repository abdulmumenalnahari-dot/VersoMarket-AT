import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:versomarket/features/Auth/presentation/page/ResetPasswordPage.dart';

class DeepLinkService {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  void initDeepLinks(BuildContext context) async {
    // Check initial link if app was in cold state (terminated)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(context, initialUri);
      }
    } catch (e) {
      debugPrint("Failed to receive initial uri: $e");
    }

    // Handle link when app is in warm state (foreground or background)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(context, uri);
    }, onError: (err) {
      debugPrint("Failed to receive uri: $err");
    });
  }

  void _handleDeepLink(BuildContext context, Uri uri) {
    debugPrint('Received deep link: $uri');
    
    // Example: https://versomarket.com/product/123
    if (uri.pathSegments.contains('product')) {
      final productId = uri.pathSegments.last;
      debugPrint('Navigate to product details: $productId');
      // Navigator.pushNamed(context, '/productDetails', arguments: productId);
    }
    
    // Handle Firebase Password Reset Link
    // Format: https://versomarket-45583.firebaseapp.com/__/auth/action?mode=resetPassword&oobCode=...
    if (uri.queryParameters['mode'] == 'resetPassword' && uri.queryParameters.containsKey('oobCode')) {
      final oobCode = uri.queryParameters['oobCode']!;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResetPasswordPage(oobCode: oobCode),
        ),
      );
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
