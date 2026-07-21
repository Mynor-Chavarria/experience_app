import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../sales_dashboard/presentation/pages/sales_dashboard_page.dart';
import '../../domain/entities/category_entity.dart';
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
    final categoriesState = ref.watch(categoriesProvider);
    final productsState = ref.watch(productsProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);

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
                      onDashboardTap: () =>
                          context.push(SalesDashboardPage.routeName),
                      onSignOutTap: _signOut,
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
                    categoriesState.when(
                      data: (categories) => _CategorySelector(
                        categories: categories,
                        selectedCategoryId: selectedCategoryId,
                        onSelected: (categoryId) {
                          ref.read(selectedCategoryIdProvider.notifier).state =
                              categoryId;
                        },
                      ),
                      loading: () => const _CategorySelectorLoading(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 26),
                    ProductSectionHeader(
                      title: _sectionTitle(
                        categoriesState.valueOrNull,
                        selectedCategoryId,
                      ),
                    ),
                    const SizedBox(height: 14),
                    productsState.when(
                      data: (products) => _ProductHorizontalList(
                        products: products,
                        onProductTap: (product) {
                          context.push(
                            ProductDetailPage.routeName,
                            extra: product,
                          );
                        },
                      ),
                      loading: () => const _ProductsLoading(),
                      error: (error, _) => _ProductsError(
                        message: error.toString(),
                        onRetry: () => ref.invalidate(productsProvider),
                      ),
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

  String _sectionTitle(
    List<CategoryEntity>? categories,
    String? selectedCategoryId,
  ) {
    if (selectedCategoryId == null) return 'Products';

    final selectedCategory = categories?.where(
      (category) => category.id == selectedCategoryId,
    );

    if (selectedCategory == null || selectedCategory.isEmpty) {
      return 'Products';
    }

    return selectedCategory.first.name;
  }

  Future<void> _signOut() async {
    final signedOut = await ref.read(authControllerProvider.notifier).signOut();
    if (signedOut && mounted) {
      context.go(LoginPage.routeName);
    }
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _CategoryChip(
              label: 'All',
              selected: selectedCategoryId == null,
              onTap: () => onSelected(null),
            );
          }

          final category = categories[index - 1];

          return _CategoryChip(
            label: category.name,
            selected: selectedCategoryId == category.id,
            onTap: () => onSelected(category.id),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemCount: categories.length + 1,
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: const Color(0xFF0878FF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF2D2E33),
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? const Color(0xFF0878FF) : const Color(0xFFE1E4EC),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

class _CategorySelectorLoading extends StatelessWidget {
  const _CategorySelectorLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 42,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.2),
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
    if (products.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No products found.',
            style: TextStyle(
              color: Color(0xFF7B7E87),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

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

class _ProductsLoading extends StatelessWidget {
  const _ProductsLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 246,
      child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
    );
  }
}

class _ProductsError extends StatelessWidget {
  const _ProductsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFE53935),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
