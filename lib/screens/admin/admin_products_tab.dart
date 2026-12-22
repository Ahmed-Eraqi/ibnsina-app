import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/admin_models.dart';
import '../../models/category.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/discount_badge.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/press_bounce.dart';
import '../../widgets/product_image.dart';
import '../../widgets/stock_badge.dart';
import 'admin_categories_screen.dart';
import 'admin_product_form_screen.dart';
import 'admin_stock_dialog.dart';

enum _VisibilityFilter { all, active, hidden }

/// Admin Products catalog tab: lists active & hidden items from GET /api/admin/products,
/// debounced search (~450ms), All/Active/Hidden filter chips, infinite scroll,
/// quick Edit / Adjust Stock / Show-Hide actions, and Add product button.
class AdminProductsTab extends StatefulWidget {
  const AdminProductsTab({
    super.key,
    required this.adminService,
    required this.categoryService,
    required this.categories,
    this.onCategoriesChanged,
  });

  final AdminService adminService;
  final CategoryService categoryService;
  final List<Category> categories;
  final VoidCallback? onCategoriesChanged;

  @override
  State<AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<AdminProductsTab> {
  static const int _pageSize = 20;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _searchDebounce;
  int _requestGen = 0;
  int _lastProductsVersion = -1;

  String _searchText = '';
  _VisibilityFilter _filter = _VisibilityFilter.all;

  List<AdminProduct> _products = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  final Set<int> _togglingIds = {};

  bool? get _isActiveParam {
    switch (_filter) {
      case _VisibilityFilter.all:
        return null;
      case _VisibilityFilter.active:
        return true;
      case _VisibilityFilter.hidden:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _lastProductsVersion = context.read<AdminProvider>().productsVersion;
    _loadProducts(reset: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 280) {
      _loadProducts(reset: false);
    }
  }

  Future<void> _loadProducts({
    required bool reset,
    bool showSpinner = true,
  }) async {
    // Check load-more guards BEFORE bumping _requestGen so scroll events
    // during an active load can never orphan the in-flight request.
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;

    final gen = ++_requestGen;

    if (reset) {
      if (showSpinner) {
        setState(() {
          _isLoading = true;
          _isLoadingMore = false;
          _errorMessage = null;
        });
      } else if (_isLoadingMore) {
        setState(() => _isLoadingMore = false);
      }
    } else {
      setState(() => _isLoadingMore = true);
    }

    final page = reset ? 1 : _currentPage + 1;

    try {
      final result = await widget.adminService.getProducts(
        search: _searchText.trim().isEmpty ? null : _searchText.trim(),
        isActive: _isActiveParam,
        page: page,
        pageSize: _pageSize,
      );
      if (!mounted || gen != _requestGen) return;

      final nextProducts =
          reset ? result.items : [..._products, ...result.items];

      setState(() {
        _products = nextProducts;
        _currentPage = result.page;
        _hasMore =
            nextProducts.length < result.total && result.items.isNotEmpty;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || gen != _requestGen) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _errorMessage = error.message;
        }
      });
    } catch (_) {
      if (!mounted || gen != _requestGen) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _errorMessage = 'Could not load products. Please try again.';
        }
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchText = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      _loadProducts(reset: true);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() => _searchText = '');
    _loadProducts(reset: true);
  }

  void _setFilter(_VisibilityFilter next) {
    if (_filter == next) return;
    HapticFeedback.selectionClick();
    setState(() => _filter = next);
    _loadProducts(reset: true);
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminCategoriesScreen(
          adminService: widget.adminService,
          categoryService: widget.categoryService,
          onCategoriesChanged: widget.onCategoriesChanged,
        ),
      ),
    );
  }

  Future<void> _openForm([AdminProduct? product]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminProductFormScreen(
          adminService: widget.adminService,
          categories: widget.categories,
          existingProduct: product,
        ),
      ),
    );
    if (!mounted || saved != true) return;
    _showSnackBar(product == null ? 'Product created.' : 'Product updated.');
  }

  Future<void> _adjustStock(AdminProduct product) async {
    final updated = await showAdjustStockDialog(
      context: context,
      product: product,
      adminService: widget.adminService,
    );
    if (!mounted || !updated) return;
    _showSnackBar('Updated stock for ${product.name}.');
  }

  Future<void> _toggleVisibility(AdminProduct product, bool nextActive) async {
    if (_togglingIds.contains(product.id)) return;
    HapticFeedback.selectionClick();
    setState(() => _togglingIds.add(product.id));

    try {
      await widget.adminService.updateVisibility(product.id, nextActive);
      if (!mounted) return;
      context.read<AdminProvider>().notifyProductsChanged();
      _showSnackBar(
        nextActive
            ? '${product.name} is now visible.'
            : '${product.name} is now hidden.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Could not update visibility. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _togglingIds.remove(product.id));
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final productsVersion = context.watch<AdminProvider>().productsVersion;
    if (productsVersion != _lastProductsVersion) {
      _lastProductsVersion = productsVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadProducts(reset: true, showSpinner: false);
      });
    }

    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.m,
              AppSpace.l,
              AppSpace.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Products', style: AppText.title),
                const SizedBox(height: AppSpace.s),
                Wrap(
                  spacing: AppSpace.s,
                  runSpacing: AppSpace.xs,
                  children: [
                    AppButton(
                      label: 'Categories',
                      icon: Icons.category_outlined,
                      variant: AppButtonVariant.secondary,
                      small: true,
                      onPressed: _openCategories,
                    ),
                    AppButton(
                      label: 'Add product',
                      icon: Icons.add_rounded,
                      small: true,
                      onPressed: () => _openForm(),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
            child: GlassSurface(
              borderRadius: AppRadius.mediumBorder,
              color: AppColors.glassSearchFill,
              child: SizedBox(
                height: AppSpace.inputHeight,
                child: Row(
                  children: [
                    const SizedBox(width: AppSpace.l),
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        style: AppText.body,
                        decoration: InputDecoration(
                          hintText: 'Search catalog (active & hidden)',
                          hintStyle: AppText.body.copyWith(
                            color: AppColors.disabledText,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_searchText.isNotEmpty)
                      IconButton(
                        onPressed: _clearSearch,
                        tooltip: 'Clear search',
                        constraints: const BoxConstraints(
                          minWidth: AppSpace.touchTarget,
                          minHeight: AppSpace.touchTarget,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      const SizedBox(width: AppSpace.l),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s),

          // Visibility filter chips
          SizedBox(
            height: AppSpace.touchTarget,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              children: [
                _VisibilityChip(
                  label: 'All',
                  selected: _filter == _VisibilityFilter.all,
                  onTap: () => _setFilter(_VisibilityFilter.all),
                ),
                const SizedBox(width: AppSpace.s),
                _VisibilityChip(
                  label: 'Active',
                  selected: _filter == _VisibilityFilter.active,
                  onTap: () => _setFilter(_VisibilityFilter.active),
                ),
                const SizedBox(width: AppSpace.s),
                _VisibilityChip(
                  label: 'Hidden',
                  selected: _filter == _VisibilityFilter.hidden,
                  onTap: () => _setFilter(_VisibilityFilter.hidden),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s),

          Expanded(child: _buildList(bottomPadding)),
        ],
      ),
    );
  }

  Widget _buildList(double bottomPadding) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _products.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load products',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _loadProducts(reset: true),
        bottomPadding: bottomPadding,
      );
    }

    if (_products.isEmpty) {
      final hasFilters =
          _searchText.trim().isNotEmpty || _filter != _VisibilityFilter.all;
      return AppEmptyState(
        icon: Icons.inventory_2_outlined,
        accentTopIcon: Icons.search_off_rounded,
        accentBottomIcon: Icons.add_circle_outline_rounded,
        title: hasFilters ? 'No matching products' : 'No products yet',
        message: hasFilters
            ? 'Try a different search or filter.'
            : 'Add your first product to populate the IbnSina catalog.',
        actionLabel: hasFilters ? 'Clear filters' : 'Add product',
        actionIcon: hasFilters ? Icons.refresh_rounded : Icons.add_rounded,
        onAction: hasFilters
            ? () {
                _searchDebounce?.cancel();
                _searchController.clear();
                setState(() {
                  _searchText = '';
                  _filter = _VisibilityFilter.all;
                });
                _loadProducts(reset: true);
              }
            : () => _openForm(),
        bottomPadding: bottomPadding,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadProducts(reset: true, showSpinner: false),
      child: ListView.separated(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          bottomPadding,
        ),
        itemCount: _products.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          if (index >= _products.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.m),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final product = _products[index];
          return _AdminProductRowCard(
            product: product,
            isToggling: _togglingIds.contains(product.id),
            onEdit: () => _openForm(product),
            onAdjustStock: () => _adjustStock(product),
            onToggleVisibility: (next) => _toggleVisibility(product, next),
          );
        },
      ),
    );
  }
}

class _AdminProductRowCard extends StatelessWidget {
  const _AdminProductRowCard({
    required this.product,
    required this.isToggling,
    required this.onEdit,
    required this.onAdjustStock,
    required this.onToggleVisibility,
  });

  final AdminProduct product;
  final bool isToggling;
  final VoidCallback onEdit;
  final VoidCallback onAdjustStock;
  final ValueChanged<bool> onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final fadeImage = !product.isActive || product.stock <= 0;

    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: ProductImage(
                  imageUrl: product.resolvedImageUrl,
                  borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
                  iconSize: AppSpace.xl,
                  // Contrast rule: fade only image tile on hidden/out-of-stock products.
                  opacity: fadeImage ? 0.45 : 1.0,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: AppText.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      '${product.category}  •  ${product.stock} in stock',
                      style: AppText.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    if (product.hasDiscount)
                      Wrap(
                        spacing: AppSpace.s,
                        runSpacing: AppSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            Formatters.price(product.price),
                            style: AppText.price.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                          Text(
                            Formatters.price(product.originalPrice!),
                            style: AppText.caption.copyWith(
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: AppColors.textSecondary,
                            ),
                          ),
                          DiscountBadge(
                            discountPercent: product.discountPercent!,
                          ),
                        ],
                      )
                    else
                      Text(
                        Formatters.price(product.price),
                        style: AppText.price,
                      ),
                    const SizedBox(height: AppSpace.s),
                    Wrap(
                      spacing: AppSpace.s,
                      runSpacing: AppSpace.xs,
                      children: [
                        StockBadge(stockStatus: product.stockStatus),
                        if (!product.isActive)
                          Container(
                            height: 26,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.m,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.mutedBg,
                              borderRadius: AppRadius.fullBorder,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Hidden',
                              style: AppText.badge.copyWith(
                                color: AppColors.mutedText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          const Divider(),
          Row(
            children: [
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpace.touchTarget,
                    AppSpace.touchTarget,
                  ),
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(
                  'Edit',
                  style: AppText.label.copyWith(color: AppColors.primary),
                ),
              ),
              TextButton.icon(
                onPressed: onAdjustStock,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpace.touchTarget,
                    AppSpace.touchTarget,
                  ),
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: Text(
                  'Stock',
                  style: AppText.label.copyWith(color: AppColors.primary),
                ),
              ),
              const Spacer(),
              Text(
                product.isActive ? 'Visible' : 'Hidden',
                style: AppText.caption,
              ),
              const SizedBox(width: AppSpace.xs),
              Switch(
                value: product.isActive,
                activeThumbColor: AppColors.surface,
                activeTrackColor: AppColors.primary,
                onChanged: isToggling ? null : onToggleVisibility,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisibilityChip extends StatelessWidget {
  const _VisibilityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpace.touchTarget,
          minWidth: AppSpace.touchTarget,
        ),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.fullBorder,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surface,
                  borderRadius: AppRadius.fullBorder,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: AppText.label.copyWith(
                    color: selected
                        ? AppColors.surface
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
