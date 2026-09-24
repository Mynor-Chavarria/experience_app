import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../sales_dashboard/presentation/pages/sales_dashboard_page.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/ecommerce_provider.dart';
import 'products_page.dart';

class AdminProductsPage extends ConsumerStatefulWidget {
  const AdminProductsPage({super.key});

  static const routeName = '/admin/products';

  @override
  ConsumerState<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends ConsumerState<AdminProductsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(adminCatalogControllerProvider, (previous, next) {
      if (!next.hasError) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(next.error.toString())));
    });

    final authState = ref.watch(authControllerProvider);
    final user = authState.valueOrNull;

    if (authState.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6FA),
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }

    if (user?.isAdmin != true) {
      return _AdminAccessDenied(
        onBack: () => context.go(ProductsPage.routeName),
      );
    }

    final categoriesState = ref.watch(categoriesProvider);
    final productsState = ref.watch(productsProvider);
    final actionState = ref.watch(adminCatalogControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Products',
          style: TextStyle(
            color: Color(0xFF1F2028),
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(SalesDashboardPage.routeName),
            icon: const Icon(
              Icons.dashboard_outlined,
              color: Color(0xFF2D2E33),
            ),
            tooltip: 'Sales dashboard',
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF2D2E33)),
            tooltip: 'Sign out',
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF0878FF),
          unselectedLabelColor: const Color(0xFF7D808A),
          indicatorColor: const Color(0xFF0878FF),
          labelStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
          tabs: const [
            Tab(text: 'Products'),
            Tab(text: 'Categories'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          productsState.when(
            data: (products) => categoriesState.when(
              data: (categories) => _ProductsAdminTab(
                products: products,
                categories: categories,
                isSaving: actionState.isLoading,
                onCreate: () => _openProductForm(categories: categories),
                onEdit: (product) =>
                    _openProductForm(product: product, categories: categories),
                onDelete: _deleteProduct,
              ),
              loading: () => const _AdminLoading(),
              error: (error, _) => _AdminError(
                message: error.toString(),
                onRetry: () => ref.invalidate(categoriesProvider),
              ),
            ),
            loading: () => const _AdminLoading(),
            error: (error, _) => _AdminError(
              message: error.toString(),
              onRetry: () => ref.invalidate(productsProvider),
            ),
          ),
          categoriesState.when(
            data: (categories) => _CategoriesAdminTab(
              categories: categories,
              isSaving: actionState.isLoading,
              onCreate: () => _openCategoryForm(),
              onEdit: _openCategoryForm,
              onDelete: _deleteCategory,
            ),
            loading: () => const _AdminLoading(),
            error: (error, _) => _AdminError(
              message: error.toString(),
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openProductForm({
    ProductEntity? product,
    required List<CategoryEntity> categories,
  }) async {
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Create a category first.')),
        );
      return;
    }

    final productId =
        product?.id ??
        ref.read(adminCatalogControllerProvider.notifier).createProductId();

    final result = await showModalBottomSheet<_ProductFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ProductFormSheet(
        productId: productId,
        product: product,
        categories: categories,
        uploadImage: ref
            .read(cloudinaryImageUploadServiceProvider)
            .uploadProductImage,
      ),
    );

    if (result == null || !mounted) return;

    final controller = ref.read(adminCatalogControllerProvider.notifier);
    final success = product == null
        ? await controller.createProduct(
            id: productId,
            name: result.name,
            price: result.price,
            image: result.image,
            categoryId: result.categoryId,
          )
        : await controller.updateProduct(
            id: product.id,
            name: result.name,
            price: result.price,
            image: result.image,
            categoryId: result.categoryId,
          );

    if (success && mounted) {
      _showSuccess(product == null ? 'Product created.' : 'Product updated.');
    }
  }

  Future<void> _openCategoryForm([CategoryEntity? category]) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CategoryFormSheet(category: category),
    );

    if (result == null || !mounted) return;

    final controller = ref.read(adminCatalogControllerProvider.notifier);
    final success = category == null
        ? await controller.createCategory(name: result)
        : await controller.updateCategory(id: category.id, name: result);

    if (success && mounted) {
      _showSuccess(
        category == null ? 'Category created.' : 'Category updated.',
      );
    }
  }

  Future<void> _deleteProduct(ProductEntity product) async {
    final confirmed = await _confirmDelete(
      title: 'Delete product',
      message: 'Delete ${product.name}?',
    );
    if (!confirmed || !mounted) return;

    final success = await ref
        .read(adminCatalogControllerProvider.notifier)
        .deleteProduct(product.id);

    if (success && mounted) _showSuccess('Product deleted.');
  }

  Future<void> _deleteCategory(CategoryEntity category) async {
    final confirmed = await _confirmDelete(
      title: 'Delete category',
      message: 'Delete ${category.name}?',
    );
    if (!confirmed || !mounted) return;

    final success = await ref
        .read(adminCatalogControllerProvider.notifier)
        .deleteCategory(category.id);

    if (success && mounted) _showSuccess('Category deleted.');
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    final signedOut = await ref.read(authControllerProvider.notifier).signOut();
    if (signedOut && mounted) {
      context.go(LoginPage.routeName);
    }
  }
}

class _ProductsAdminTab extends StatelessWidget {
  const _ProductsAdminTab({
    required this.products,
    required this.categories,
    required this.isSaving,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ProductEntity> products;
  final List<CategoryEntity> categories;
  final bool isSaving;
  final VoidCallback onCreate;
  final ValueChanged<ProductEntity> onEdit;
  final ValueChanged<ProductEntity> onDelete;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _AdminHeaderAction(
            title: 'Products',
            count: products.length,
            buttonLabel: 'Add product',
            icon: Icons.add_shopping_cart_rounded,
            isDisabled: isSaving || categories.isEmpty,
            onPressed: onCreate,
          ),
        ),
        if (products.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _AdminEmptyState(message: 'No products yet.'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
              itemBuilder: (context, index) => _ProductAdminTile(
                product: products[index],
                onEdit: () => onEdit(products[index]),
                onDelete: () => onDelete(products[index]),
              ),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemCount: products.length,
            ),
          ),
      ],
    );
  }
}

class _CategoriesAdminTab extends StatelessWidget {
  const _CategoriesAdminTab({
    required this.categories,
    required this.isSaving,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final List<CategoryEntity> categories;
  final bool isSaving;
  final VoidCallback onCreate;
  final ValueChanged<CategoryEntity> onEdit;
  final ValueChanged<CategoryEntity> onDelete;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _AdminHeaderAction(
            title: 'Categories',
            count: categories.length,
            buttonLabel: 'Add category',
            icon: Icons.add_rounded,
            isDisabled: isSaving,
            onPressed: onCreate,
          ),
        ),
        if (categories.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _AdminEmptyState(message: 'No categories yet.'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
              itemBuilder: (context, index) => _CategoryAdminTile(
                category: categories[index],
                onEdit: () => onEdit(categories[index]),
                onDelete: () => onDelete(categories[index]),
              ),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemCount: categories.length,
            ),
          ),
      ],
    );
  }
}

class _AdminHeaderAction extends StatelessWidget {
  const _AdminHeaderAction({
    required this.title,
    required this.count,
    required this.buttonLabel,
    required this.icon,
    required this.isDisabled,
    required this.onPressed,
  });

  final String title;
  final int count;
  final String buttonLabel;
  final IconData icon;
  final bool isDisabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$title ($count)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1F2028),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: isDisabled ? null : onPressed,
            icon: Icon(icon, size: 18),
            label: Text(buttonLabel),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0878FF),
              disabledBackgroundColor: const Color(0xFFB0B8D8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductAdminTile extends StatelessWidget {
  const _ProductAdminTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductEntity product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E7EF)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 58,
              height: 58,
              color: const Color(0xFFEFF2F7),
              child: product.image.isEmpty
                  ? const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF7D808A),
                    )
                  : Image.network(product.image, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1F2028),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.categoryName.isEmpty
                      ? 'No category'
                      : product.categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF7D808A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Q ${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF0878FF),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          _IconAction(icon: Icons.edit_outlined, onPressed: onEdit),
          _IconAction(
            icon: Icons.delete_outline_rounded,
            color: const Color(0xFFE53935),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _CategoryAdminTile extends StatelessWidget {
  const _CategoryAdminTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final CategoryEntity category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E7EF)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.grid_view_rounded,
              color: Color(0xFF0878FF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1F2028),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _IconAction(icon: Icons.edit_outlined, onPressed: onEdit),
          _IconAction(
            icon: Icons.delete_outline_rounded,
            color: const Color(0xFFE53935),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.onPressed,
    this.color = const Color(0xFF5C6370),
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: color),
      tooltip: icon == Icons.edit_outlined ? 'Edit' : 'Delete',
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({
    required this.productId,
    required this.categories,
    required this.uploadImage,
    this.product,
  });

  final String productId;
  final ProductEntity? product;
  final List<CategoryEntity> categories;
  final Future<String> Function(XFile file, {required String productId})
  uploadImage;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late String _categoryId;
  late String _currentImageUrl;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  String? _imageError;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(2),
    );
    _currentImageUrl = product?.image ?? '';
    final productCategoryId = product?.categoryId;
    final hasProductCategory = widget.categories.any(
      (category) => category.id == productCategoryId,
    );
    _categoryId = hasProductCategory
        ? productCategoryId!
        : widget.categories.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return _FormSheetFrame(
      title: product == null ? 'New product' : 'Edit product',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AdminTextField(
              controller: _nameController,
              label: 'Name',
              validator: _required,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            _AdminTextField(
              controller: _priceController,
              label: 'Price (Q)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              validator: _validPrice,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            _ProductImagePicker(
              imageUrl: _currentImageUrl,
              imageBytes: _selectedImageBytes,
              errorText: _imageError,
              isUploading: _isUploading,
              onPick: _pickImage,
              onClear: _clearImage,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: _inputDecoration('Category'),
              items: widget.categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _categoryId = value;
                });
              },
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _isUploading ? null : _submit,
              icon: _isUploading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isUploading ? 'Uploading' : 'Save'),
              style: _primaryButtonStyle,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final pickedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (pickedImage == null) return;

      final bytes = await pickedImage.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedImage = pickedImage;
        _selectedImageBytes = bytes;
        _imageError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _imageError = 'Could not select the image.';
      });
    }
  }

  void _clearImage() {
    setState(() {
      _currentImageUrl = '';
      _selectedImage = null;
      _selectedImageBytes = null;
      _imageError = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    var imageUrl = _currentImageUrl;
    final imageToUpload = _selectedImage;

    if (imageToUpload != null) {
      setState(() {
        _isUploading = true;
        _imageError = null;
      });

      try {
        imageUrl = await widget.uploadImage(
          imageToUpload,
          productId: widget.productId,
        );
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isUploading = false;
          _imageError = error.toString();
        });
        return;
      }
    }

    if (!mounted) return;

    Navigator.of(context).pop(
      _ProductFormResult(
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        image: imageUrl.trim(),
        categoryId: _categoryId,
      ),
    );
  }
}

class _ProductImagePicker extends StatelessWidget {
  const _ProductImagePicker({
    required this.imageUrl,
    required this.imageBytes,
    required this.errorText,
    required this.isUploading,
    required this.onPick,
    required this.onClear,
  });

  final String imageUrl;
  final Uint8List? imageBytes;
  final String? errorText;
  final bool isUploading;
  final VoidCallback onPick;
  final VoidCallback onClear;

  bool get _hasImage => imageBytes != null || imageUrl.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: _inputDecoration(
        'Product image',
      ).copyWith(errorText: errorText),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 82,
              height: 82,
              color: const Color(0xFFEFF2F7),
              child: _buildPreview(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: isUploading ? null : onPick,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(_hasImage ? 'Change image' : 'Choose image'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                if (_hasImage)
                  IconButton(
                    onPressed: isUploading ? null : onClear,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Remove image',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final bytes = imageBytes;
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover);
    }

    if (imageUrl.isNotEmpty) {
      return Image.network(imageUrl, fit: BoxFit.cover);
    }

    return const Icon(Icons.inventory_2_outlined, color: Color(0xFF7D808A));
  }
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({this.category});

  final CategoryEntity? category;

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheetFrame(
      title: widget.category == null ? 'New category' : 'Edit category',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AdminTextField(
              controller: _nameController,
              label: 'Name',
              validator: _required,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save'),
              style: _primaryButtonStyle,
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_nameController.text.trim());
  }
}

class _FormSheetFrame extends StatelessWidget {
  const _FormSheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1F2028),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminTextField extends StatelessWidget {
  const _AdminTextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      decoration: _inputDecoration(label),
      style: const TextStyle(
        color: Color(0xFF1A1D2E),
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _AdminLoading extends StatelessWidget {
  const _AdminLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(strokeWidth: 2.4));
  }
}

class _AdminError extends StatelessWidget {
  const _AdminError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFE53935),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _AdminEmptyState extends StatelessWidget {
  const _AdminEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF7D808A),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AdminAccessDenied extends StatelessWidget {
  const _AdminAccessDenied({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 42,
                  color: Color(0xFF7D808A),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Admin access required.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1F2028),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Go back'),
                  style: _primaryButtonStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductFormResult {
  const _ProductFormResult({
    required this.name,
    required this.price,
    required this.image,
    required this.categoryId,
  });

  final String name;
  final double price;
  final String image;
  final String categoryId;
}

InputDecoration _inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: const Color(0xFFF7F8FB),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFD1D3DA), width: 1.3),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF0878FF), width: 1.5),
    ),
  );
}

String? _required(String? value) {
  if ((value ?? '').trim().isEmpty) return 'Required field.';
  return null;
}

String? _validPrice(String? value) {
  final price = double.tryParse((value ?? '').trim());
  if (price == null) return 'Enter a valid price.';
  if (price <= 0) return 'Price must be greater than zero.';
  return null;
}

final ButtonStyle _primaryButtonStyle = FilledButton.styleFrom(
  backgroundColor: const Color(0xFF0878FF),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
);
