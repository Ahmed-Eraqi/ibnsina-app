import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import 'edit_profile_screen.dart';

/// Profile tab with live user details, Edit Profile (PUT /api/Auth/me),
/// Admin view switch, session refresh, Sign out, and bottom clearance above
/// the floating capsule navigation bar.
class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.onSignInTap,
  });

  final VoidCallback onSignInTap;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _isRefreshing = false;
  bool _isLoggingOut = false;

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(),
      ),
    );
    if (!mounted || updated != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profile updated.')));
  }

  Future<void> _testRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final response = await context.read<AuthProvider>().refreshSession();
      if (!mounted) return;
      final expiryText = Formatters.localDateTime(response.expiresAt);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Session refreshed. Expires $expiryText.')),
        );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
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
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    if (user == null) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.person_outline_rounded,
          accentTopIcon: Icons.location_on_outlined,
          accentBottomIcon: Icons.verified_user_outlined,
          title: 'Sign in to your account',
          message:
              'Save your delivery address, view order history, and check out faster.',
          actionLabel: 'Sign in',
          actionIcon: Icons.login_rounded,
          onAction: widget.onSignInTap,
          bottomPadding: bottomPadding,
        ),
      );
    }

    final isBusy = _isRefreshing || _isLoggingOut;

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
            AppButton(
              label: 'Edit profile',
              icon: Icons.edit_outlined,
              onPressed: isBusy ? null : _openEditProfile,
            ),
            const SizedBox(height: AppSpace.m),
            if (auth.isAdmin) ...[
              AppButton(
                label: 'Switch to admin',
                variant: AppButtonVariant.secondary,
                icon: Icons.admin_panel_settings_outlined,
                onPressed: isBusy ? null : auth.switchToAdmin,
              ),
              const SizedBox(height: AppSpace.m),
            ],
            AppButton(
              label: 'Refresh session',
              variant: AppButtonVariant.secondary,
              icon: Icons.sync_rounded,
              isLoading: _isRefreshing,
              onPressed: isBusy ? null : _testRefresh,
            ),
            const SizedBox(height: AppSpace.m),
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.danger,
              icon: Icons.logout_rounded,
              isLoading: _isLoggingOut,
              onPressed: isBusy ? null : _logout,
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
                  color: user.isAdmin ? AppColors.infoBg : AppColors.successBg,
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
