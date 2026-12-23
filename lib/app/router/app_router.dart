import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/supabase_client.dart';
import '../../features/auth/account_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/cart/checkout_screen.dart';
import '../../features/catalog/product_detail_screen.dart';
import '../../features/explore/explore_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/seller/seller_create_store_screen.dart';
import '../../features/seller/seller_dashboard_screen.dart';
import '../../features/seller/seller_orders_screen.dart';
import '../../features/seller/seller_products_screen.dart';
import '../../features/seller/seller_store_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final session = SupabaseBootstrap.client.auth.currentSession;
      final isAuth = session != null;
      final loggingIn = state.uri.path == '/login';

      if (!isAuth && !loggingIn && state.uri.path.startsWith('/seller')) {
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/explore',
        builder: (context, state) =>
            ExploreScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) =>
            ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/cart/:storeId',
        builder: (context, state) =>
            CartScreen(storeId: state.pathParameters['storeId']!),
      ),
      GoRoute(
        path: '/checkout/:storeId',
        builder: (context, state) =>
            CheckoutScreen(storeId: state.pathParameters['storeId']!),
      ),
      GoRoute(
        path: '/seller/dashboard',
        builder: (context, state) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: '/seller/orders',
        builder: (context, state) => const SellerOrdersScreen(),
      ),
      GoRoute(
        path: '/seller/products',
        builder: (context, state) => const SellerProductsScreen(),
      ),
      GoRoute(
        path: '/seller/store',
        builder: (context, state) => const SellerStoreScreen(),
      ),
      GoRoute(
        path: '/seller/store/create',
        builder: (context, state) => const SellerCreateStoreScreen(),
      ),
    ],
  );
});
