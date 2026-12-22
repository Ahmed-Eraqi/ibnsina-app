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
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/press_bounce.dart';
import '../../widgets/status_chip.dart';
import 'admin_order_detail_screen.dart';

/// Admin Orders tab: status filter chips, infinite-scroll pagination (20/page),
/// pull to refresh, and navigation to AdminOrderDetailScreen.
class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({
    super.key,
    required this.adminService,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final AdminService adminService;
  final String? selectedStatus;
  final ValueChanged<String?> onStatusSelected;

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  static const int _pageSize = 20;
  static const List<String?> _statuses = [
    null,
    'Pending',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  final ScrollController _scrollController = ScrollController();

  List<AdminOrderSummary> _orders = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _requestGen = 0;
  int _lastOrdersVersion = -1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _lastOrdersVersion = context.read<AdminProvider>().ordersVersion;
    _loadOrders(reset: true);
  }

  @override
  void didUpdateWidget(covariant AdminOrdersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedStatus != oldWidget.selectedStatus) {
      _loadOrders(reset: true);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 280) {
      _loadOrders(reset: false);
    }
  }

  Future<void> _loadOrders({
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
      final result = await widget.adminService.getOrders(
        status: widget.selectedStatus,
        page: page,
        pageSize: _pageSize,
      );
      if (!mounted || gen != _requestGen) return;

      final nextOrders = reset ? result.items : [..._orders, ...result.items];

      setState(() {
        _orders = nextOrders;
        _currentPage = result.page;
        _hasMore = nextOrders.length < result.total && result.items.isNotEmpty;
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
          _errorMessage = 'Could not load orders. Please try again.';
        }
      });
    }
  }

  Future<void> _openDetail(AdminOrderSummary order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminOrderDetailScreen(
          orderId: order.id,
          adminService: widget.adminService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersVersion = context.watch<AdminProvider>().ordersVersion;
    if (ordersVersion != _lastOrdersVersion) {
      _lastOrdersVersion = ordersVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadOrders(reset: true, showSpinner: false);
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
              AppSpace.l,
              AppSpace.l,
              AppSpace.s,
            ),
            child: Text('Orders', style: AppText.title),
          ),
          SizedBox(
            height: AppSpace.touchTarget,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
              itemCount: _statuses.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s),
              itemBuilder: (context, index) {
                final status = _statuses[index];
                final selected = widget.selectedStatus == status;
                return _FilterChipPill(
                  label: status ?? 'All',
                  selected: selected,
                  onTap: () {
                    if (selected) return;
                    HapticFeedback.selectionClick();
                    widget.onStatusSelected(status);
                  },
                );
              },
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

    if (_errorMessage != null && _orders.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load orders',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _loadOrders(reset: true),
        bottomPadding: bottomPadding,
      );
    }

    if (_orders.isEmpty) {
      final hasFilter = widget.selectedStatus != null;
      return AppEmptyState(
        icon: Icons.receipt_long_outlined,
        accentTopIcon: Icons.filter_list_rounded,
        accentBottomIcon: Icons.check_circle_outline_rounded,
        title: hasFilter
            ? 'No ${widget.selectedStatus!.toLowerCase()} orders'
            : 'No orders yet',
        message: hasFilter
            ? 'There are no orders with this status right now.'
            : 'Customer orders will appear here as soon as they are placed.',
        actionLabel: hasFilter ? 'Show all orders' : 'Refresh',
        actionIcon: hasFilter ? Icons.list_rounded : Icons.refresh_rounded,
        onAction: hasFilter
            ? () => widget.onStatusSelected(null)
            : () => _loadOrders(reset: true),
        bottomPadding: bottomPadding,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadOrders(reset: true, showSpinner: false),
      child: ListView.separated(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          bottomPadding,
        ),
        itemCount: _orders.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          if (index >= _orders.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.m),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final order = _orders[index];
          return AdminOrderSummaryCard(
            order: order,
            onTap: () => _openDetail(order),
          );
        },
      ),
    );
  }
}

/// Reusable admin order card used in both AdminOrdersTab and Dashboard Recent Orders.
class AdminOrderSummaryCard extends StatelessWidget {
  const AdminOrderSummaryCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  final AdminOrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemsLabel =
        order.itemCount == 1 ? '1 item' : '${order.itemCount} items';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mediumBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumBorder,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.orderNumber,
                        style: AppText.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${order.customerName}  •  $itemsLabel',
                  style: AppText.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  Formatters.localDateTime(order.orderDate),
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: AppSpace.s,
                        runSpacing: AppSpace.xs,
                        children: [
                          StatusChip.order(order.status),
                          StatusChip.payment(order.paymentStatus),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(
                      Formatters.price(order.totalAmount),
                      style: AppText.price,
                      maxLines: 1,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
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
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
