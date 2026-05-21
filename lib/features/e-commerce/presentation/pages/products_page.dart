import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/product_entity.dart';
import '../providers/ecommerce_provider.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';
import '../widgets/ecommerce_bottom_nav_bar.dart';
import '../widgets/ecommerce_home_app_bar.dart';
import '../widgets/home_banner_carousel.dart';
import '../widgets/product_card.dart';
import '../widgets/product_section_header.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  static const routeName = '/products';

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(homeBannersProvider);
    final currentBannerIndex = ref.watch(bannerIndexProvider);
    final cartCount = ref.watch(cartItemsCountProvider);
    final tabIndex = ref.watch(homeTabProvider);
    final perfectForYouProducts = ref.watch(perfectForYouProductsProvider);
    final summerProducts = ref.watch(summerProductsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EcommerceHomeAppBar(
                      cartCount: cartCount,
                      onCartTap: () => context.push(CartPage.routeName),
                    ),
                    HomeBannerCarousel(
                      banners: banners,
                      currentIndex: currentBannerIndex,
                      onPageChanged: (index) {
                        ref.read(bannerIndexProvider.notifier).setIndex(index);
                      },
                      controller: _pageController,
                    ),
                    const SizedBox(height: 26),
                    const ProductSectionHeader(title: 'Perfect for you'),
                    const SizedBox(height: 14),
                    _ProductHorizontalList(
                      products: perfectForYouProducts,
                      onProductTap: (product) {
                        context.push(
                          ProductDetailPage.routeName,
                          extra: product,
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    const ProductSectionHeader(title: 'For this summer'),
                    const SizedBox(height: 14),
                    _ProductHorizontalList(
                      products: summerProducts,
                      onProductTap: (product) {
                        context.push(
                          ProductDetailPage.routeName,
                          extra: product,
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            EcommerceBottomNavBar(
              currentIndex: tabIndex,
              onChanged: (index) {
                ref.read(homeTabProvider.notifier).select(index);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductHorizontalList extends StatelessWidget {
  const _ProductHorizontalList({
    required this.products,
    required this.onProductTap,
  });

  final List<ProductEntity> products;
  final ValueChanged<ProductEntity> onProductTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 246,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemBuilder: (context, index) => ProductCard(
          product: products[index],
          onTap: () => onProductTap(products[index]),
        ),
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemCount: products.length,
      ),
    );
  }
}
