import 'package:material_ui/material_ui.dart';

import '../core/config/api_config.dart';
import '../core/network/api_exception.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import '../models/category.dart';
import '../services/category_service.dart';
import '../widgets/app_background.dart';
import '../widgets/app_logo_tile.dart';

/// Temporary F1 verification screen.
/// Proves the theme tokens, ambient background, bounce scroll, pull-to-refresh,
/// and live API connection (GET /api/Categories) work end-to-end on the phone.
class CategoriesTestScreen extends StatefulWidget {
  const CategoriesTestScreen({super.key, required this.categoryService});

  final CategoryService categoryService;

  @override
  State<CategoriesTestScreen> createState() => _CategoriesTestScreenState();
}

class _CategoriesTestScreenState extends State<CategoriesTestScreen> {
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
        _errorMessage = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        // Transparent so the fixed ambient washes behind the scaffold remain visible.
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderBar(onRefresh: () => _loadCategories(showSpinner: true)),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _StateView(
        icon: Icons.wifi_off_rounded,
        title: 'Could not load categories',
        message:
            '$_errorMessage\n\nTarget: ${ApiConfig.baseUrl}/api/Categories',
        actionLabel: 'Try again',
        onAction: () => _loadCategories(showSpinner: true),
      );
    }

    if (_categories.isEmpty) {
      return _StateView(
        icon: Icons.category_outlined,
        title: 'No categories yet',
        message: 'Pull down or tap refresh to check again.',
        actionLabel: 'Refresh',
        onAction: () => _loadCategories(showSpinner: true),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadCategories(showSpinner: false),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        itemCount: _categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _StatusBanner(count: _categories.length);
          }
          return _CategoryCard(category: _categories[index - 1]);
        },
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                  'F1 Live API Check',
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Soft raised circular button with a guaranteed 48x48 tap area.
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onRefresh,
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
                child: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xs),
      child: Row(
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
              '$count loaded',
              style: AppText.badge.copyWith(color: AppColors.successText),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final hasDescription =
        category.description != null && category.description!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        // Product and list cards stay solid white — never gradients.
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
          const SizedBox(width: AppSpace.s),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s,
              vertical: AppSpace.xs,
            ),
            decoration: const BoxDecoration(
              color: AppColors.pendingBg,
              borderRadius: AppRadius.fullBorder,
            ),
            child: Text(
              '#${category.id}',
              style: AppText.badge.copyWith(color: AppColors.pendingText),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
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
              child: Icon(icon, color: AppColors.primary, size: AppSpace.xxl),
            ),
            const SizedBox(height: AppSpace.l),
            Text(title, style: AppText.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.s),
            Text(
              message,
              style: AppText.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xl),
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: AppRadius.mediumBorder,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onAction,
                  borderRadius: AppRadius.mediumBorder,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpace.buttonHeight,
                      minWidth: AppSpace.xxl * 5,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.xl,
                        vertical: AppSpace.m,
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          actionLabel,
                          style: AppText.button,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
