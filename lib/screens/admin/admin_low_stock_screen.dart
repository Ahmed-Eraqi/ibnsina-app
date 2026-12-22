import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/product_image.dart';
import '../../widgets/soft_surface.dart';
import '../../widgets/stock_badge.dart';
import 'admin_stock_dialog.dart';

/// Displays active products with stock <= 20 (including 0) from
/// GET /api/admin/products/low-stock with a quick Restock action.
class AdminLowStockScreen extends StatefulWidget {
  const AdminLowStockScreen({
    super.key,
    required this.adminService,
  });

  final AdminService adminService;

  @override
  State<AdminLowStockScreen> createState() => _AdminLowStockScreenState();
}

class _AdminLowStockScreenState extends State<AdminLowStockScreen> {
  List<AdminProduct> _items = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final items = await widget.adminService.getLowStock();
      if (!mounted) return;
      setState(() {
        _items = items;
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
        _errorMessage = 'Could not load low-stock items. Please try again.';
      });
    }
  }

  Future<void> _restock(AdminProduct product) async {
    final updated = await showAdjustStockDialog(
      context: context,
      product: product,
      adminService: widget.adminService,
      title: 'Restock product',
    );
    if (!mounted || !updated) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Updated stock for ${product.name}.')));
    await _load(showSpinner: false);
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Low stock alerts',
                            style: AppText.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Active items with 20 or fewer units left',
                            style: AppText.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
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

    if (_errorMessage != null && _items.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load low stock',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _load(showSpinner: true),
      );
    }

    if (_items.isEmpty) {
      return AppEmptyState(
        icon: Icons.inventory_2_outlined,
        accentTopIcon: Icons.check_circle_outline_rounded,
        accentBottomIcon: Icons.verified_outlined,
        title: 'Inventory looks healthy',
        message: 'Every active product currently has more than 20 units in stock.',
        actionLabel: 'Refresh',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _load(showSpinner: true),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _load(showSpinner: false),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          final product = _items[index];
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
                SizedBox(
                  width: 56,
                  height: 56,
                  child: ProductImage(
                    imageUrl: product.resolvedImageUrl,
                    borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
                    iconSize: AppSpace.xl,
                    opacity: product.stock <= 0 ? 0.45 : 1.0,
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
                        '${product.category}  •  ${Formatters.price(product.price)}',
                        style: AppText.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpace.s),
                      Row(
                        children: [
                          StockBadge(stockStatus: product.stockStatus),
                          const SizedBox(width: AppSpace.s),
                          Text(
                            '${product.stock} left',
                            style: AppText.label.copyWith(
                              color: product.stock <= 0
                                  ? AppColors.danger
                                  : AppColors.lowText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                AppButton(
                  label: 'Restock',
                  small: true,
                  onPressed: () => _restock(product),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
