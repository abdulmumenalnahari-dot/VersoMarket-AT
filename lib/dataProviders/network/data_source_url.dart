class DataSourceURL {
  // ── T-Fashion API (products, auth, carousel, categories)
  static const String baseUrl = 'https://backend-course-6tuu.onrender.com/api/';

  // ── Fieldwork API (cart, wallet, orders, reviews, pdf, profile,
  //                   promo, notifications, loyalty, wishlist, admin)
  static const String fieldworkBaseUrl = 'https://fieldwork-1.onrender.com/api/';

  static String baseImage = 'https://toffan.net/';

  // ──────────────── T-Fashion Endpoints ──────────────────────────────────────
  static const String carousel = 'carousel';
  static const String categories = 'categories';
  static const String featuredProducts = 'products/featured';
  static const String allProducts = 'products';
  static const String productById = 'products/'; // append id
  static const String productsByCategory = 'categories/'; // append category/products
  static const String signup = 'auth/register';
  static const String login = 'auth/login';

  // ──────────────── Fieldwork Endpoints ──────────────────────────────────────

  // Cart
  static const String cartAdd = 'cart/add';
  static String cartGet(int userId) => 'cart/$userId';

  // Wallet
  static const String walletCharge = 'wallet/charge';
  static String walletBalance(int userId) => 'wallet/balance/$userId';

  // Orders
  static const String ordersCheckout = 'orders/checkout';
  static String orderHistory(int userId) => 'orders/user/$userId';

  // Reviews
  static const String reviewsAdd = 'reviews/add';

  // PDF / Invoice
  static String invoicePdf(String trackingId) => 'pdf/invoice/$trackingId';

  // Profile
  static String profileGet(int userId) => 'profile/$userId';
  static String profileUpdate(int userId) => 'profile/update/$userId';

  // Promo Codes
  static const String promoValidate = 'promo/validate';

  // Notifications
  static String notifications(int userId) => 'notifications/$userId';

  // Loyalty
  static String loyaltyPoints(int userId) => 'loyalty/points/$userId';

  // Wishlist
  static String wishlist(int userId) => 'wishlist/$userId';

  // Admin
  static const String adminStats = 'admin/stats';

  // ──────────────── Legacy (kept for compatibility) ────────────────────────
  static String getAllNews =
      'https://newsapi.org/v2/top-headlines?sources=google-news-sa&apiKey=28de98b3419e464dadd0a67bf8baa5ec';
  static String getAllBrands = 'brand';
  static String getAllproducts = 'products';
  static String getAllMarkets = 'markets';
  static String getAllHome = 'images';
  static String getAllCategories = 'category';
  static String barcodeCheck = 'form';
  static String CountryBoycott = 'country_status';
  static String getAllCountrys = 'country';
  static String updateuser = 'updateUser';
  static String getAllcompletion = 'completion';
  static String uploadCompletion = 'uploadCompletion';
  static String submit_sugessation = 'submit_sugessation';
  static String updateCompletion = 'updateCompletion';
  static String getAllSlied = 'story_by_id';
  static String cover = 'stories_covers/';
  static String photo = 'slides_photos/';
  static String live_channels = 'live_channels';
  static String addBrand = 'form/brand';
  static String linkProduct = 'form/alternative_product';
  static String linkBrand = 'form/alternative_brand';
  static String getAlternativeProduct = 'products/alternative';
  static String addProduct = 'form/products';
  static String alternativeBrand = 'alternative_brand/alternative';
  static String rumors = 'news_fake';
  static String Barcode = 'barcode';
  static String api_brand = 'ai/api_brand';
  static String links_attack = 'links_attack';
  static String getAlternativeBrand = 'alternative_brand';
  static String getBoycottBrand = 'brand';
  static String statistics_number = 'offline/statistics_number';
  static String sendShare = 'total_people';
  static String countUsers = 'form/total_people/count';
  static String stories = 'form/stories';
}
