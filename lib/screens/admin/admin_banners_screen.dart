import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../models/promo_banner.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/admin_image_picker.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/soft_surface.dart';
import 'admin_banner_form_screen.dart';

/// Admin Manage Banners screen listing active & hidden Home banners from
/// GET /api/admin/banners with pull-to-refresh, quick Show/Hide toggle,
/// Add/Edit form navigation, and Delete confirmation dialog.
class AdminBannersScreen extends StatefulWidget {
  const AdminBannersScreen({
    super.key,
    required this.adminService,
    required this.categoryService,
    this.imagePicker,
  });

  final AdminService adminService;
  final CategoryService categoryService;

  /// Optional file picker override forwarded to AdminBannerFormScreen in tests.
  final ImageFilePicker? imagePicker;

  @override
  State<AdminBannersScreen> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<AdminBannersScreen> {
  List<PromoBanner> _banners = const [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<int> _togglingIds = {};

  @override
  void initState() {
    super.initState();
    _loadBanners(showSpinner: true);
  }

  Future<void> _loadBanners({required bool showSpinner}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final items = await widget.adminService.getAdminBanners();
      if (!mounted) return;
      items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      setState(() {
        _banners = items;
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
        _errorMessage = 'Could not load banners. Please try again.';
      });
    }
  }

  Future<void> _openForm([PromoBanner? banner]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminBannerFormScreen(
          adminService: widget.adminService,
          categoryService: widget.categoryService,
          existingBanner: banner,
          imagePicker: widget.imagePicker,
        ),
      ),
    );
    if (!mounted || saved != true) return;

    await _loadBanners(showSpinner: false);
    if (!mounted) return;
    _showSnackBar(banner == null ? 'Banner created.' : 'Banner updated.');
  }

  Future<void> _toggleVisibility(PromoBanner banner, bool nextActive) async {
    if (_togglingIds.contains(banner.id)) return;
    HapticFeedback.selectionClick();
    setState(() => _togglingIds.add(banner.id));

    try {
      final updated = await widget.adminService.updateBannerVisibility(
        banner.id,
        nextActive,
      );
      if (!mounted) return;
      final nextList = List<PromoBanner>.from(_banners);
      final idx = nextList.indexWhere((b) => b.id == banner.id);
      if (idx >= 0) {
        nextList[idx] = updated;
      }
      setState(() => _banners = nextList);
      _showSnackBar(
        nextActive
            ? '"${banner.title}" is now visible on Home.'
            : '"${banner.title}" is now hidden.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Could not update banner visibility. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _togglingIds.remove(banner.id));
      }
    }
  }

  Future<void> _confirmDelete(PromoBanner banner) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (_) => _DeleteBannerDialog(
        adminService: widget.adminService,
        banner: banner,
      ),
    );
    if (!mounted || deleted != true) return;

    await _loadBanners(showSpinner: false);
    if (!mounted) return;
    _showSnackBar('Deleted "${banner.title}".');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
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
                    SoftIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: Text(
                        'Banners',
                        style: AppText.heading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppButton(
                      label: 'Add banner',
                      icon: Icons.add_rounded,
                      small: true,
                      onPressed: () => _openForm(),
                    ),
                  ],
                ),
              ),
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

    if (_errorMessage != null && _banners.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load banners',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _loadBanners(showSpinner: true),
      );
    }

    if (_banners.isEmpty) {
      return AppEmptyState(
        icon: Icons.view_carousel_outlined,
        accentTopIcon: Icons.add_photo_alternate_outlined,
        accentBottomIcon: Icons.campaign_outlined,
        title: 'No banners yet',
        message:
            'Add promotional banners to highlight offers, categories, or featured products on Home.',
        actionLabel: 'Add banner',
        actionIcon: Icons.add_rounded,
        onAction: () => _openForm(),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadBanners(showSpinner: false),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        itemCount: _banners.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          final banner = _banners[index];
          return _AdminBannerCard(
            banner: banner,
            isToggling: _togglingIds.contains(banner.id),
            onEdit: () => _openForm(banner),
            onDelete: () => _confirmDelete(banner),
            onToggleVisibility: (next) => _toggleVisibility(banner, next),
          );
        },
      ),
    );
  }
}

class _AdminBannerCard extends StatelessWidget {
  const _AdminBannerCard({
    required this.banner,
    required this.isToggling,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleVisibility,
  });

  final PromoBanner banner;
  final bool isToggling;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleVisibility;

  String get _actionLabel {
    if (banner.isCategoryAction) return 'Category';
    if (banner.isProductAction) return 'Product';
    return 'Display only';
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = banner.resolvedImageUrl;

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
          // Wide banner thumbnail (fade only image when hidden; keep text/badges opaque)
          ClipRRect(
            borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
            child: AspectRatio(
              aspectRatio: 2.1,
              child: Opacity(
                opacity: banner.isActive ? 1.0 : 0.45,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: AppGradients.imagePlaceholder,
                  ),
                  child: resolvedUrl != null
                      ? Image.network(
                          resolvedUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.primary,
                              size: AppSpace.xxl,
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.view_carousel_outlined,
                            color: AppColors.primary,
                            size: AppSpace.xxl,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.m),
          Text(
            banner.title,
            style: AppText.bodyStrong,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (banner.subtitle != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              banner.subtitle!,
              style: AppText.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpace.s),
          Wrap(
            spacing: AppSpace.s,
            runSpacing: AppSpace.xs,
            children: [
              _PillTag(
                label: 'Order ${banner.sortOrder}',
                bg: AppColors.pendingBg,
                fg: AppColors.pendingText,
              ),
              _PillTag(
                label: _actionLabel,
                bg: banner.isTappable ? AppColors.infoBg : AppColors.mutedBg,
                fg: banner.isTappable
                    ? AppColors.infoText
                    : AppColors.mutedText,
              ),
              if (!banner.isActive)
                const _PillTag(
                  label: 'Hidden',
                  bg: AppColors.mutedBg,
                  fg: AppColors.mutedText,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          const Divider(),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s,
            runSpacing: AppSpace.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSpace.touchTarget,
                        AppSpace.touchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s,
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
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSpace.touchTarget,
                        AppSpace.touchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s,
                      ),
                      foregroundColor: AppColors.danger,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      'Delete',
                      style: AppText.label.copyWith(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    banner.isActive ? 'Visible' : 'Hidden',
                    style: AppText.caption,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Switch(
                    value: banner.isActive,
                    activeThumbColor: AppColors.surface,
                    activeTrackColor: AppColors.primary,
                    onChanged: isToggling ? null : onToggleVisibility,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.fullBorder,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppText.badge.copyWith(color: fg),
        maxLines: 1,
      ),
    );
  }
}

class _DeleteBannerDialog extends StatefulWidget {
  const _DeleteBannerDialog({
    required this.adminService,
    required this.banner,
  });

  final AdminService adminService;
  final PromoBanner banner;

  @override
  State<_DeleteBannerDialog> createState() => _DeleteBannerDialogState();
}

class _DeleteBannerDialogState extends State<_DeleteBannerDialog> {
  bool _isDeleting = false;
  String? _errorMessage;

  Future<void> _delete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.adminService.deleteBanner(widget.banner.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = 'Could not delete banner. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Delete banner?', style: AppText.heading),
            const SizedBox(height: AppSpace.s),
            Text(
              'Delete "${widget.banner.title}"? This removes it from the Home carousel immediately.',
              style: AppText.body.copyWith(color: AppColors.textSecondary),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpace.m),
              Text(
                _errorMessage!,
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpace.l),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.secondary,
                    small: true,
                    onPressed: _isDeleting
                        ? null
                        : () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: AppButton(
                    label: 'Delete',
                    variant: AppButtonVariant.danger,
                    small: true,
                    isLoading: _isDeleting,
                    onPressed: _isDeleting ? null : _delete,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
