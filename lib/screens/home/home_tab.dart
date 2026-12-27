import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/category_icons.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../models/promo_banner.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/product_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';
import '../../widgets/app_skeleton.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/press_bounce.dart';
import '../../widgets/product_card.dart';
import '../auth/login_screen.dart';
import '../product/product_detail_screen.dart';

/// Main customer catalog tab:
/// scroll-away logo row, pinned frosted glass search bar (450ms debounce),
/// auto-advancing banner slider, category row, and 2-column infinite-scroll grid.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.productService,
    required this.categories,
    required this.selectedCategoryId,
    required this.clearSearchSignal,
    required this.onCategorySelected,
    required this.onRefreshCategories,
    required this.onSignInTap,
    required this.onAvatarTap,
  });

  final ProductService productService;
  final List<Category> categories;
  final int? selectedCategoryId;
  final int clearSearchSignal;
  final ValueChanged<int?> onCategorySelected;
  final Future<void> Function() onRefreshCategories;
  final VoidCallback onSignInTap;
  final VoidCallback onAvatarTap;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const int _pageSize = 20;
  static const double _cardExtent = 256;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _searchDebounce;
  int _requestGeneration = 0;

  String _searchText = '';

  List<PromoBanner> _banners = const [];
  List<Product> _products = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isOpeningBannerProduct = false;
  String? _errorMessage;

  final Set<int> _addingProductIds = {};

  bool get _isSearching => _searchText.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadBanners();
    _loadProducts(reset: true);
  }

  @override
  void didUpdateWidget(covariant HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    final clearRequested =
        widget.clearSearchSignal != oldWidget.clearSearchSignal;
    final categoryChanged =
        widget.selectedCategoryId != oldWidget.selectedCategoryId;

    if (clearRequested) {
      _searchDebounce?.cancel();
      _searchController.clear();
      _searchText = '';
    }

    if (clearRequested || categoryChanged) {
      if (_scrollController.hasClients && _scrollController.offset > 0) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
      _loadProducts(reset: true);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({
    required bool reset,
    bool showSkeleton = true,
  }) async {
    // Check load-more guards BEFORE bumping _requestGeneration so scroll events
    // during an active load can never orphan the in-flight request.
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;

    final generation = ++_requestGeneration;

    if (reset) {
      if (showSkeleton) {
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

    final nextPage = reset ? 1 : _currentPage + 1;

    try {
      final result = await widget.productService.getProducts(
        search: _isSearching ? _searchText.trim() : null,
        categoryId: _isSearching ? null : widget.selectedCategoryId,
        page: nextPage,
        pageSize: _pageSize,
      );

      // Ignore stale responses if the user changed search or category mid-flight.
      if (!mounted || generation != _requestGeneration) return;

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
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _errorMessage = error.message;
        }
      });
      if (!reset) {
        _showSnackBar(error.message);
      }
    } catch (_) {
      if (!mounted || generation != _requestGeneration) return;
      const fallback = 'Could not load products. Please try again.';
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _errorMessage = fallback;
        }
      });
      if (!reset) {
        _showSnackBar(fallback);
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 280) {
      _loadProducts(reset: false);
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

  void _selectCategory(int? categoryId) {
    if (widget.selectedCategoryId == categoryId) return;
    HapticFeedback.selectionClick();
    widget.onCategorySelected(categoryId);
  }

  Future<void> _loadBanners() async {
    try {
      final items = await widget.productService.getActiveBanners();
      if (!mounted) return;
      setState(() => _banners = items);
    } catch (_) {
      // Collapse banners silently on error so categories & products stay usable.
      if (!mounted) return;
      if (_banners.isNotEmpty) {
        setState(() => _banners = const []);
      }
    }
  }

  Future<void> _handleBannerTap(PromoBanner banner) async {
    if (!banner.isTappable) return;

    if (banner.isCategoryAction) {
      HapticFeedback.selectionClick();
      if (_searchText.isNotEmpty) {
        _searchDebounce?.cancel();
        _searchController.clear();
        setState(() => _searchText = '');
      }
      widget.onCategorySelected(banner.targetId);
      return;
    }

    if (banner.isProductAction) {
      if (_isOpeningBannerProduct) return;
      HapticFeedback.selectionClick();
      _isOpeningBannerProduct = true;
      try {
        final product = await widget.productService.getById(banner.targetId!);
        if (!mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
              initialProduct: product,
              productService: widget.productService,
            ),
          ),
        );
      } on ApiException catch (error) {
        if (!mounted) return;
        _showSnackBar(
          error.statusCode == 404
              ? 'This product is no longer available.'
              : error.message,
        );
      } catch (_) {
        if (!mounted) return;
        _showSnackBar('Could not open this product. Please try again.');
      } finally {
        _isOpeningBannerProduct = false;
      }
    }
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      _loadBanners(),
      widget.onRefreshCategories(),
      _loadProducts(reset: true, showSkeleton: false),
    ]);
  }

  Future<void> _handleQuickAdd(Product product) async {
    if (_addingProductIds.contains(product.id) || product.isOutOfStock) return;

    final auth = context.read<AuthProvider>();

    if (!auth.isLoggedIn) {
      final result = await Navigator.of(context).push<AuthResult>(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(fromOnboarding: false),
        ),
      );

      // Only auto-add if Sign In or Sign Up succeeded AND the account is a customer.
      if (!mounted || result != AuthResult.authenticated || auth.isAdmin) {
        return;
      }
    }

    setState(() => _addingProductIds.add(product.id));

    try {
      await context.read<CartProvider>().addItem(
            productId: product.id,
            quantity: 1,
          );
      if (!mounted) return;
      _showSnackBar('Added to cart');
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Could not add item to cart. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _addingProductIds.remove(product.id));
      }
    }
  }

  void _openProductDetails(Product product) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          initialProduct: product,
          productService: widget.productService,
          heroTag: 'product-image-${product.id}',
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 1. Scroll-away logo row (+ Admin switch button when applicable)
            SliverToBoxAdapter(
              child: _HomeHeader(
                auth: auth,
                onSignInTap: widget.onSignInTap,
                onAvatarTap: widget.onAvatarTap,
              ),
            ),

            // 2. Pinned frosted glass search bar on a completely transparent sliver header
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedSearchBarDelegate(
                controller: _searchController,
                hasText: _searchText.isNotEmpty,
                onChanged: _onSearchChanged,
                onClear: _clearSearch,
              ),
            ),

            // 3 & 4. Collapsible promo banner + horizontal categories (hidden while searching)
            SliverToBoxAdapter(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _isSearching
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_banners.isNotEmpty) ...[
                            const SizedBox(height: AppSpace.s),
                            _HomeBannerSlider(
                              banners: _banners,
                              isPaused: _isSearching,
                              onBannerTap: _handleBannerTap,
                            ),
                            const SizedBox(height: AppSpace.m),
                          ] else
                            const SizedBox(height: AppSpace.s),
                          _CategoryStrip(
                            categories: widget.categories,
                            selectedCategoryId: widget.selectedCategoryId,
                            onSelect: _selectCategory,
                          ),
                          const SizedBox(height: AppSpace.m),
                        ],
                      ),
              ),
            ),

            // Section label when searching
            if (_isSearching)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.l,
                    AppSpace.s,
                    AppSpace.l,
                    AppSpace.m,
                  ),
                  child: Text(
                    'Results for "${_searchText.trim()}"',
                    style: AppText.heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

            // 5. 2-column product grid (skeleton / error / empty / products)
            ..._buildGridSlivers(bottomPadding),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGridSlivers(double bottomPadding) {
    const gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: AppSpace.m,
      crossAxisSpacing: AppSpace.m,
      mainAxisExtent: _cardExtent,
    );

    if (_isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.l,
            0,
            AppSpace.l,
            bottomPadding,
          ),
          sliver: SliverGrid(
            gridDelegate: gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (_, _) => const AppSkeletonCard(),
              childCount: 6,
            ),
          ),
        ),
      ];
    }

    if (_errorMessage != null && _products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.xl,
              bottomPadding,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  color: AppColors.primary,
                  size: AppSpace.xxl,
                ),
                const SizedBox(height: AppSpace.m),
                Text(
                  'Could not load products',
                  style: AppText.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  _errorMessage!,
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.l),
                AppButton(
                  label: 'Try again',
                  small: true,
                  onPressed: () => _loadProducts(reset: true),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    if (_products.isEmpty) {
      final hasFilters = _isSearching || widget.selectedCategoryId != null;

      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.xl,
              bottomPadding,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: AppSpace.xxl * 2 + AppSpace.s,
                  height: AppSpace.xxl * 2 + AppSpace.s,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.largeBorder,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Icon(
                    Icons.search_off_rounded,
                    color: AppColors.primary,
                    size: AppSpace.xxl,
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                Text(
                  hasFilters ? 'No matching products' : 'No products available',
                  style: AppText.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  hasFilters
                      ? 'Try another search term or browse all categories.'
                      : 'Pull down to refresh the catalog.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                if (hasFilters) ...[
                  const SizedBox(height: AppSpace.l),
                  AppButton(
                    label: 'Show all products',
                    small: true,
                    onPressed: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      final hadCategory = widget.selectedCategoryId != null;
                      setState(() => _searchText = '');
                      if (hadCategory) {
                        widget.onCategorySelected(null);
                      } else {
                        _loadProducts(reset: true);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
        sliver: SliverGrid(
          gridDelegate: gridDelegate,
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final product = _products[index];
              return ProductCard(
                product: product,
                heroTag: 'product-image-${product.id}',
                isAdding: _addingProductIds.contains(product.id),
                onTap: () => _openProductDetails(product),
                onAddTap: () => _handleQuickAdd(product),
              );
            },
            childCount: _products.length,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            bottomPadding,
          ),
          child: _isLoadingMore
              ? const Center(child: CircularProgressIndicator())
              : const SizedBox.shrink(),
        ),
      ),
    ];
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.auth,
    required this.onSignInTap,
    required this.onAvatarTap,
  });

  final AuthProvider auth;
  final VoidCallback onSignInTap;
  final VoidCallback onAvatarTap;

  String get _initial {
    final name = auth.user?.fullName.trim() ?? '';
    return name.isEmpty ? 'U' : name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.m,
        AppSpace.l,
        AppSpace.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppLogoTile(),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Text(
                  'IbnSina Pharma',
                  style: AppText.title.copyWith(color: AppColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpace.s),
              if (auth.isLoggedIn)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onAvatarTap,
                    borderRadius: AppRadius.fullBorder,
                    child: Container(
                      width: AppSpace.touchTarget,
                      height: AppSpace.touchTarget,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.fullBorder,
                        border: Border.all(color: AppColors.surface, width: 1.5),
                        boxShadow: AppShadows.soft,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initial,
                        style: AppText.heading.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpace.touchTarget,
                    minWidth: AppSpace.touchTarget,
                  ),
                  child: Center(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onSignInTap,
                        borderRadius: AppRadius.fullBorder,
                        child: Container(
                          height: AppSpace.smallButtonHeight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.l,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.fullBorder,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 1.5,
                            ),
                            boxShadow: AppShadows.soft,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Sign in',
                            style: AppText.label.copyWith(
                              color: AppColors.primary,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (auth.isAdmin) ...[
            const SizedBox(height: AppSpace.s),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: 'Back to admin',
                variant: AppButtonVariant.secondary,
                small: true,
                icon: Icons.admin_panel_settings_outlined,
                onPressed: auth.switchToAdmin,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pinned search bar with a completely transparent outer sliver background so
/// cards and ambient washes blur smoothly behind the Frosted Liquid Glass bar.
class _PinnedSearchBarDelegate extends SliverPersistentHeaderDelegate {
  _PinnedSearchBarDelegate({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  static const double _height = 68;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.s,
        AppSpace.l,
        AppSpace.s,
      ),
      alignment: Alignment.center,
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
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  style: AppText.body,
                  decoration: InputDecoration(
                    hintText: 'Search products',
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
              if (hasText)
                IconButton(
                  onPressed: onClear,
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
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedSearchBarDelegate oldDelegate) {
    return oldDelegate.hasText != hasText ||
        oldDelegate.controller != controller;
  }
}

/// Auto-advancing live Home banner carousel backed by GET /api/Banners.
/// Timer only runs when there are 2+ banners, pauses while dragging or searching,
/// and disposes cleanly.
class _HomeBannerSlider extends StatefulWidget {
  const _HomeBannerSlider({
    required this.banners,
    required this.isPaused,
    required this.onBannerTap,
  });

  final List<PromoBanner> banners;
  final bool isPaused;
  final ValueChanged<PromoBanner> onBannerTap;

  @override
  State<_HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<_HomeBannerSlider> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _activeIndex = 0;
  bool _userInteracting = false;

  bool get _canAutoAdvance => !widget.isPaused && widget.banners.length > 1;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant _HomeBannerSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activeIndex >= widget.banners.length && widget.banners.isNotEmpty) {
      _activeIndex = 0;
      if (_controller.hasClients) {
        _controller.jumpToPage(0);
      }
    }
    if (_canAutoAdvance) {
      if (_timer == null) _startTimer();
    } else {
      _stopTimer();
    }
  }

  @override
  void dispose() {
    _stopTimer();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() {
    _stopTimer();
    if (!_canAutoAdvance) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted ||
          !_canAutoAdvance ||
          _userInteracting ||
          !_controller.hasClients) {
        return;
      }
      final nextIndex = (_activeIndex + 1) % widget.banners.length;
      _controller.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
          child: Listener(
            onPointerDown: (_) => _userInteracting = true,
            onPointerUp: (_) => _userInteracting = false,
            onPointerCancel: (_) => _userInteracting = false,
            child: Container(
              height: 164,
              decoration: BoxDecoration(
                borderRadius: AppRadius.largeBorder,
                boxShadow: AppShadows.card,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.largeBorder,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: banners.length,
                  onPageChanged: (index) {
                    setState(() => _activeIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return _PromoBannerSlide(
                      banner: banner,
                      onTap: banner.isTappable
                          ? () => widget.onBannerTap(banner)
                          : null,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: AppSpace.s),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < banners.length; i++) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _activeIndex ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _activeIndex
                        ? AppColors.primary
                        : AppColors.dotInactive,
                    borderRadius: AppRadius.fullBorder,
                  ),
                ),
                if (i < banners.length - 1)
                  const SizedBox(width: AppSpace.xs + 2),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _PromoBannerSlide extends StatelessWidget {
  const _PromoBannerSlide({
    required this.banner,
    required this.onTap,
  });

  final PromoBanner banner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = banner.resolvedImageUrl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(gradient: AppGradients.primary),
              child: resolvedUrl != null
                  ? Image.network(
                      resolvedUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    )
                  : const SizedBox.shrink(),
            ),
            // Compact bottom-only scrim keeps the top ~56% of the banner photo bright
            // while ensuring crisp white text legibility across the bottom band.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.56, 0.80, 1.0],
                  colors: [
                    AppColors.text.withValues(alpha: 0.0),
                    AppColors.text.withValues(alpha: 0.0),
                    AppColors.text.withValues(alpha: 0.34),
                    AppColors.text.withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.l),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.title,
                          style: AppText.heading.copyWith(
                            color: AppColors.surface,
                            shadows: [
                              Shadow(
                                color: AppColors.text.withValues(alpha: 0.45),
                                offset: const Offset(0, 1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (banner.subtitle != null) ...[
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            banner.subtitle!,
                            style: AppText.caption.copyWith(
                              color: AppColors.surface.withValues(alpha: 0.94),
                              shadows: [
                                Shadow(
                                  color: AppColors.text.withValues(alpha: 0.40),
                                  offset: const Offset(0, 1),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (banner.isTappable) ...[
                    const SizedBox(width: AppSpace.m),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.m,
                        vertical: AppSpace.s,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.92),
                        borderRadius: AppRadius.fullBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner.isCategoryAction ? 'Browse' : 'View',
                            style: AppText.badge.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpace.xs),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelect,
  });

  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.xs,
        ),
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.m),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final category = isAll ? null : categories[index - 1];
          final isSelected = isAll
              ? selectedCategoryId == null
              : selectedCategoryId == category!.id;
          final label = isAll ? 'All' : category!.name;
          final icon =
              isAll ? Icons.grid_view_rounded : iconForCategoryName(label);

          return PressBounce(
            child: InkWell(
              onTap: () => onSelect(category?.id),
              borderRadius: AppRadius.mediumBorder,
              child: SizedBox(
                width: 68,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: AppRadius.mediumBorder,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          width: 1.5,
                        ),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Icon(
                        icon,
                        color:
                            isSelected ? AppColors.surface : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs + 2),
                    Text(
                      label,
                      style: AppText.caption.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
