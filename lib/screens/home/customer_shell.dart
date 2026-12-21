import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/category.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/category_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';
import '../auth/login_screen.dart';

/// Main customer shell with the floating capsule bottom navigation bar.
/// Hosts live categories on Home plus guest/signed-in shells for Cart, Orders, and Profile
/// until F3a/F3b fill in the full shopping screens.
class CustomerShell extends StatefulWidget {
  const CustomerShell({
    super.key,
    required this.categoryService,
  });

  final CategoryService categoryService;

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _currentTab = 0;

  Future<void> _openLogin() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(fromOnboarding: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navItems = const [
      AppBottomNavItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      AppBottomNavItem(
        label: 'Cart',
        icon: Icons.shopping_cart_outlined,
        activeIcon: Icons.shopping_cart_rounded,
      ),
      AppBottomNavItem(
        label: 'Orders',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
      ),
      AppBottomNavItem(
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Let tab lists scroll smoothly behind the floating capsule nav bar.
        extendBody: true,
        body: IndexedStack(
          index: _currentTab,
          children: [
            _HomeTab(
              categoryService: widget.categoryService,
              onSignInTap: _openLogin,
              onAvatarTap: () => setState(() => _currentTab = 3),
            ),
            _GuestOrPlaceholderTab(
              icon: Icons.shopping_cart_outlined,
              guestTitle: 'Sign in to view your cart',
              guestMessage:
                  'Browse products freely and sign in whenever you are ready to order.',
              signedInTitle: 'Your cart',
              signedInMessage:
                  'Full cart management and live item badge are coming in Milestone F3a.',
              onSignInTap: _openLogin,
            ),
            _GuestOrPlaceholderTab(
              icon: Icons.receipt_long_outlined,
              guestTitle: 'Sign in to view your orders',
              guestMessage:
                  'Track pending deliveries, view receipts, and reorder past purchases.',
              signedInTitle: 'Your orders',
              signedInMessage:
                  'Checkout, order history, and cancellation are coming in Milestone F3b.',
              onSignInTap: _openLogin,
            ),
            _ProfileTab(onSignInTap: _openLogin),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          items: navItems,
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({
    required this.categoryService,
    required this.onSignInTap,
    required this.onAvatarTap,
  });

  final CategoryService categoryService;
  final VoidCallback onSignInTap;
  final VoidCallback onAvatarTap;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  List<Category> _categories = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final items = await widget.categoryService.getAll();
      if (!mounted) return;
      setState(() {
        _categories = items;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load categories. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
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
            child: Row(
              children: [
                const AppLogoTile(),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IbnSina Pharma',
                        style: AppText.title.copyWith(color: AppColors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        auth.isLoggedIn
                            ? 'Welcome, ${auth.user!.fullName}'
                            : 'Browsing as guest',
                        style: AppText.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                if (auth.isLoggedIn)
                  _UserAvatarButton(
                    fullName: auth.user!.fullName,
                    onTap: widget.onAvatarTap,
                  )
                else
                  _GuestSignInPill(onTap: widget.onSignInTap),
              ],
            ),
          ),
          if (auth.isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.l,
                AppSpace.xs,
                AppSpace.l,
                AppSpace.s,
              ),
              child: AppButton(
                label: 'Back to admin',
                variant: AppButtonVariant.secondary,
                small: true,
                icon: Icons.admin_panel_settings_outlined,
                onPressed: auth.switchToAdmin,
              ),
            ),
          Expanded(
            child: _buildBody(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(double bottomPadding) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xl,
            bottomPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: AppColors.primary,
                size: AppSpace.xxl,
              ),
              const SizedBox(height: AppSpace.m),
              Text(
                'Could not load categories',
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
                onPressed: () => _loadCategories(showSpinner: true),
              ),
            ],
          ),
        ),
      );
    }

    if (_categories.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xl,
            bottomPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.category_outlined,
                color: AppColors.primary,
                size: AppSpace.xxl,
              ),
              const SizedBox(height: AppSpace.m),
              Text('No categories yet', style: AppText.heading),
              const SizedBox(height: AppSpace.l),
              AppButton(
                label: 'Refresh',
                small: true,
                onPressed: () => _loadCategories(showSpinner: true),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadCategories(showSpinner: false),
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          bottomPadding,
        ),
        itemCount: _categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Row(
              children: [
                Expanded(child: Text('Categories', style: AppText.heading)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.m,
                    vertical: AppSpace.xs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: AppRadius.fullBorder,
                  ),
                  child: Text(
                    '${_categories.length} loaded',
                    style: AppText.badge.copyWith(color: AppColors.successText),
                  ),
                ),
              ],
            );
          }

          final category = _categories[index - 1];
          final hasDescription = category.description != null &&
              category.description!.trim().isNotEmpty;

          return Container(
            padding: const EdgeInsets.all(AppSpace.m),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mediumBorder,
              border: Border.all(color: AppColors.surface, width: 1.5),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSpace.touchTarget,
                  height: AppSpace.touchTarget,
                  decoration: BoxDecoration(
                    gradient: AppGradients.imagePlaceholder,
                    borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
                  ),
                  child: const Icon(
                    Icons.medication_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: AppText.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (hasDescription) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          category.description!.trim(),
                          style: AppText.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GuestSignInPill extends StatelessWidget {
  const _GuestSignInPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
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
              height: AppSpace.smallButtonHeight,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.fullBorder,
                border: Border.all(color: AppColors.surface, width: 1.5),
                boxShadow: AppShadows.soft,
              ),
              alignment: Alignment.center,
              child: Text(
                'Sign in',
                style: AppText.label.copyWith(color: AppColors.primary),
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatarButton extends StatelessWidget {
  const _UserAvatarButton({
    required this.fullName,
    required this.onTap,
  });

  final String fullName;
  final VoidCallback onTap;

  String get _initial {
    final trimmed = fullName.trim();
    return trimmed.isEmpty ? 'U' : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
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
            style: AppText.heading.copyWith(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _GuestOrPlaceholderTab extends StatelessWidget {
  const _GuestOrPlaceholderTab({
    required this.icon,
    required this.guestTitle,
    required this.guestMessage,
    required this.signedInTitle,
    required this.signedInMessage,
    required this.onSignInTap,
  });

  final IconData icon;
  final String guestTitle;
  final String guestMessage;
  final String signedInTitle;
  final String signedInMessage;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    return SafeArea(
      bottom: false,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xl,
            bottomPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: AppSpace.xxl,
                ),
              ),
              const SizedBox(height: AppSpace.l),
              Text(
                isLoggedIn ? signedInTitle : guestTitle,
                style: AppText.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.s),
              Text(
                isLoggedIn ? signedInMessage : guestMessage,
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              if (!isLoggedIn) ...[
                const SizedBox(height: AppSpace.l),
                AppButton(
                  label: 'Sign in',
                  small: true,
                  onPressed: onSignInTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  const _ProfileTab({required this.onSignInTap});

  final VoidCallback onSignInTap;

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  bool _isRefreshing = false;
  bool _isLoggingOut = false;

  Future<void> _testRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final response = await context.read<AuthProvider>().refreshSession();
      if (!mounted) return;
      final expiryText = Formatters.localDateTime(response.expiresAt);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Session refreshed. Expires $expiryText.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    await context.read<AuthProvider>().logout();
    if (mounted) {
      setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return _GuestOrPlaceholderTab(
        icon: Icons.person_outline_rounded,
        guestTitle: 'Sign in to your account',
        guestMessage:
            'Save your delivery address, view order history, and check out faster.',
        signedInTitle: '',
        signedInMessage: '',
        onSignInTap: widget.onSignInTap,
      );
    }

    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.l,
          AppSpace.l,
          bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Profile', style: AppText.title),
            const SizedBox(height: AppSpace.l),
            _ProfileCard(user: user),
            const SizedBox(height: AppSpace.l),
            if (auth.isAdmin) ...[
              AppButton(
                label: 'Switch to admin',
                variant: AppButtonVariant.primary,
                icon: Icons.admin_panel_settings_outlined,
                onPressed: auth.switchToAdmin,
              ),
              const SizedBox(height: AppSpace.m),
            ],
            AppButton(
              label: 'Refresh session',
              variant: AppButtonVariant.secondary,
              icon: Icons.sync_rounded,
              isLoading: _isRefreshing,
              onPressed: _isRefreshing || _isLoggingOut ? null : _testRefresh,
            ),
            const SizedBox(height: AppSpace.m),
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.danger,
              icon: Icons.logout_rounded,
              isLoading: _isLoggingOut,
              onPressed: _isLoggingOut || _isRefreshing ? null : _logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  user.fullName,
                  style: AppText.heading,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.m,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color:
                      user.isAdmin ? AppColors.infoBg : AppColors.successBg,
                  borderRadius: AppRadius.fullBorder,
                ),
                child: Text(
                  user.role,
                  style: AppText.badge.copyWith(
                    color: user.isAdmin
                        ? AppColors.infoText
                        : AppColors.successText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          const Divider(),
          const SizedBox(height: AppSpace.m),
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user.email,
          ),
          const SizedBox(height: AppSpace.m),
          _InfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: (user.phone != null && user.phone!.trim().isNotEmpty)
                ? user.phone!
                : 'Not added yet',
          ),
          const SizedBox(height: AppSpace.m),
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Delivery address',
            value: (user.address != null && user.address!.trim().isNotEmpty)
                ? user.address!
                : 'Not added yet',
          ),
          const SizedBox(height: AppSpace.m),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Member since',
            value: Formatters.localDateTime(user.createdAt),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: AppSpace.l + AppSpace.xs),
        const SizedBox(width: AppSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption),
              const SizedBox(height: AppSpace.xs),
              Text(value, style: AppText.body),
            ],
          ),
        ),
      ],
    );
  }
}
