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

  List<Product> _products = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  final Set<int> _addingProductIds = {};

  bool get _isSearching => _searchText.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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

  Future<void> _onRefresh() async {
    await Future.wait([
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
                          const SizedBox(height: AppSpace.s),
                          _HomeBannerSlider(isPaused: _isSearching),
                          const SizedBox(height: AppSpace.m),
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

class _BannerItem {
  const _BannerItem({
    required this.icon,
    required this.eyebrow,
    required this.headline,
  });

  final IconData icon;
  final String eyebrow;
  final String headline;
}

/// Auto-advancing 3-slide placeholder banner (non-tappable per PLAN.md).
/// Timer pauses while the user drags or while searching, and disposes cleanly.
class _HomeBannerSlider extends StatefulWidget {
  const _HomeBannerSlider({required this.isPaused});

  final bool isPaused;

  @override
  State<_HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<_HomeBannerSlider> {
  static const List<_BannerItem> _slides = [
    _BannerItem(
      icon: Icons.verified_user_outlined,
      eyebrow: 'Trusted Healthcare',
      headline: 'Genuine medicines delivered to your door',
    ),
    _BannerItem(
      icon: Icons.health_and_safety_outlined,
      eyebrow: 'Daily Wellness',
      headline: 'Vitamins, skin care, and everyday essentials',
    ),
    _BannerItem(
      icon: Icons.local_shipping_outlined,
      eyebrow: 'Simple Checkout',
      headline: 'Pay on delivery or by card, track every order',
    ),
  ];

  final PageController _controller = PageController();
  Timer? _timer;
  int _activeIndex = 0;
  bool _userInteracting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant _HomeBannerSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused && !oldWidget.isPaused) {
      _stopTimer();
    } else if (!widget.isPaused && oldWidget.isPaused) {
      _startTimer();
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
    if (widget.isPaused) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted ||
          widget.isPaused ||
          _userInteracting ||
          !_controller.hasClients) {
        return;
      }
      final nextIndex = (_activeIndex + 1) % _slides.length;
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
          child: Listener(
            onPointerDown: (_) => _userInteracting = true,
            onPointerUp: (_) => _userInteracting = false,
            onPointerCancel: (_) => _userInteracting = false,
            child: SizedBox(
              height: 152,
              child: ClipRRect(
                borderRadius: AppRadius.largeBorder,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _activeIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: AppGradients.primary,
                      ),
                      padding: const EdgeInsets.all(AppSpace.l),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  slide.eyebrow,
                                  style: AppText.caption.copyWith(
                                    color: AppColors.surface,
                                  ),
                                ),
                                const SizedBox(height: AppSpace.xs),
                                Text(
                                  slide.headline,
                                  style: AppText.heading.copyWith(
                                    color: AppColors.surface,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.m),
                          Container(
                            width: AppSpace.xxl * 2,
                            height: AppSpace.xxl * 2,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.16),
                              borderRadius: AppRadius.mediumBorder,
                            ),
                            child: Icon(
                              slide.icon,
                              color: AppColors.surface,
                              size: AppSpace.xxl,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < _slides.length; i++) ...[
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
              if (i < _slides.length - 1) const SizedBox(width: AppSpace.xs + 2),
            ],
          ],
        ),
      ],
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
