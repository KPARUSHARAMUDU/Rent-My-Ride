class ApiEndpoints {
  ApiEndpoints._();

  // Base URL - change for production
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1'; // Android emulator localhost
  static const String baseUrlIos = 'http://localhost:8080/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';

  // User
  static const String userProfile = '/users/me';

  // Products
  static const String products = '/products';
  static String productById(int id) => '/products/$id';
  static String productsByFarmer(int farmerId) => '/products/farmer/$farmerId';
  static const String productSearch = '/products/search';

  // Categories
  static const String categories = '/categories';

  // Cart & Orders
  static const String orders = '/orders';
  static String orderById(int id) => '/orders/$id';
  static String orderByNumber(String number) => '/orders/number/$number';

  // Payments
  static const String createPaymentOrder = '/payments/create-order';
  static const String verifyPayment = '/payments/verify';

  // Delivery
  static String deliveryTracking(int orderId) => '/delivery/order/$orderId';

  // Upload
  static const String upload = '/upload';

  // Weather
  static const String weather = '/weather';

  // AI
  static const String cropRecommendation = '/ai/crop-recommendation';

  // Analytics (Farmer)
  static const String analyticsSales = '/analytics/sales';
  static const String analyticsProducts = '/analytics/products';
}
