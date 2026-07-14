import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/local_storage/local_storage_service.dart';
import 'features/e-commerce/presentation/pages/cart_page.dart';
import 'features/e-commerce/domain/entities/product_entity.dart';
import 'features/e-commerce/presentation/pages/admin_products_page.dart';
import 'features/e-commerce/presentation/pages/product_detail_page.dart';
import 'features/e-commerce/presentation/pages/products_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/onboarding/presentation/pages/interests_page.dart';
import 'features/payment/presentation/pages/checkout_page.dart';
import 'features/sales_dashboard/presentation/pages/sales_dashboard_page.dart';

final GoRouter _router = GoRouter(
  initialLocation: LoginPage.routeName,
  routes: [
    GoRoute(
      path: LoginPage.routeName,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: SignUpPage.routeName,
      builder: (context, state) => const SignUpPage(),
    ),
    GoRoute(
      path: OnboardingPage.routeName,
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: InterestsPage.routeName,
      builder: (context, state) => const InterestsPage(),
    ),
    GoRoute(
      path: ProductsPage.routeName,
      builder: (context, state) => const ProductsPage(),
    ),
    GoRoute(
      path: AdminProductsPage.routeName,
      builder: (context, state) => const AdminProductsPage(),
    ),
    GoRoute(
      path: SalesDashboardPage.routeName,
      builder: (context, state) => const SalesDashboardPage(),
    ),
    GoRoute(
      path: CartPage.routeName,
      builder: (context, state) => const CartPage(),
    ),
    GoRoute(
      path: CheckoutPage.routeName,
      builder: (context, state) => const CheckoutPage(),
    ),
    GoRoute(
      path: ProductDetailPage.routeName,
      builder: (context, state) {
        final product = state.extra;
        if (product is! ProductEntity) {
          return const ProductsPage();
        }
        return ProductDetailPage(product: product);
      },
    ),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Experience App',
      theme: ThemeData(
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: Colors.white,
      ),
      routerConfig: _router,
    );
  }
}
