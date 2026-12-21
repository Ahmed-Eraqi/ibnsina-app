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
import '../../providers/auth_provider.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';

/// Separate Admin Home shell reached automatically when an Admin signs in.
/// Full admin dashboard, orders, products, low stock, and users tabs arrive in F4.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _isRefreshing = false;
  bool _isLoggingOut = false;

  Future<void> _testRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final response = await context.read<AuthProvider>().refreshSession();
      if (!mounted) return;
      final expiryText = Formatters.localDateTime(response.expiresAt);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Admin session refreshed. Expires $expiryText.')),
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

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gradient header is explicitly allowed on the admin dashboard.
            Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.large),
                  bottomRight: Radius.circular(AppRadius.large),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.l,
                    AppSpace.m,
                    AppSpace.l,
                    AppSpace.xl,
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
                              'Admin Portal',
                              style: AppText.caption.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              user?.fullName ?? 'Administrator',
                              style: AppText.title.copyWith(
                                color: AppColors.surface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (user != null)
                              Text(
                                user.email,
                                style: AppText.caption.copyWith(
                                  color: AppColors.surface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpace.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpace.l),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.largeBorder,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 1.5,
                        ),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.admin_panel_settings_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpace.s),
                              Text('Admin home ready', style: AppText.heading),
                            ],
                          ),
                          const SizedBox(height: AppSpace.s),
                          Text(
                            'Role-based routing is active. Dashboard metrics, order management, catalog editing, low stock alerts, and user role controls will be added in Milestone F4.',
                            style: AppText.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.l),
                    AppButton(
                      label: 'Switch to shopping',
                      icon: Icons.storefront_outlined,
                      onPressed: auth.switchToShopping,
                    ),
                    const SizedBox(height: AppSpace.m),
                    AppButton(
                      label: 'Refresh session',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.sync_rounded,
                      isLoading: _isRefreshing,
                      onPressed:
                          _isRefreshing || _isLoggingOut ? null : _testRefresh,
                    ),
                    const SizedBox(height: AppSpace.m),
                    AppButton(
                      label: 'Sign out',
                      variant: AppButtonVariant.danger,
                      icon: Icons.logout_rounded,
                      isLoading: _isLoggingOut,
                      onPressed:
                          _isLoggingOut || _isRefreshing ? null : _logout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
