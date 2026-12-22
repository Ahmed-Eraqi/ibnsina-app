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
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';

/// Admin Users tab backed by GET /api/Users and PUT /api/Users/{id}/role.
/// Prevents the signed-in admin from changing their own role.
class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  final Set<int> _updatingUserIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final admin = context.read<AdminProvider>();
      if (!admin.hasLoadedUsers && !admin.isLoadingUsers) {
        admin.loadUsers();
      }
    });
  }

  Future<void> _confirmRoleChange(User target) async {
    if (_updatingUserIds.contains(target.id)) return;
    final nextRole = target.isAdmin ? 'User' : 'Admin';

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.largeBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Change role to $nextRole?', style: AppText.heading),
                const SizedBox(height: AppSpace.s),
                Text(
                  '${target.fullName} will become $nextRole. The change takes effect on their next sign-in or token refresh.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.l),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Cancel',
                        variant: AppButtonVariant.secondary,
                        small: true,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: AppButton(
                        label: 'Confirm',
                        small: true,
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _updatingUserIds.add(target.id));
    try {
      await context.read<AdminProvider>().updateUserRole(target.id, nextRole);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${target.fullName} is now $nextRole.')),
        );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not change role. Please try again.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _updatingUserIds.remove(target.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthProvider>().user?.id;
    final admin = context.watch<AdminProvider>();
    final users = admin.users;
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Users', style: AppText.title),
                if (users.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    users.length == 1 ? '1 account' : '${users.length} accounts',
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _buildList(admin, users, currentUserId, bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    AdminProvider admin,
    List<User> users,
    int? currentUserId,
    double bottomPadding,
  ) {
    if (admin.isLoadingUsers && users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (admin.usersError != null && users.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load users',
        message: admin.usersError!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => admin.loadUsers(),
        bottomPadding: bottomPadding,
      );
    }

    if (users.isEmpty) {
      return AppEmptyState(
        icon: Icons.people_outline_rounded,
        accentTopIcon: Icons.person_outline_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'No users found',
        message: 'Pull down or tap refresh to reload accounts.',
        actionLabel: 'Refresh',
        actionIcon: Icons.refresh_rounded,
        onAction: () => admin.loadUsers(),
        bottomPadding: bottomPadding,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => admin.loadUsers(showSpinner: false),
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          bottomPadding,
        ),
        itemCount: users.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          final user = users[index];
          final isSelf = user.id == currentUserId;
          final isBusy = _updatingUserIds.contains(user.id);

          return Container(
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mediumBorder,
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
                        style: AppText.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.m,
                        vertical: AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: user.isAdmin
                            ? AppColors.infoBg
                            : AppColors.successBg,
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
                const SizedBox(height: AppSpace.xs),
                Text(
                  user.email,
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.phone != null && user.phone!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(user.phone!, style: AppText.caption),
                ],
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Joined ${Formatters.localDateTime(user.createdAt)}',
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpace.m),
                if (isSelf)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.m,
                      vertical: AppSpace.xs,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.mutedBg,
                      borderRadius: AppRadius.fullBorder,
                    ),
                    child: Text(
                      'You (cannot change own role)',
                      style: AppText.caption,
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: user.isAdmin ? 'Change to User' : 'Make Admin',
                      variant: AppButtonVariant.secondary,
                      small: true,
                      isLoading: isBusy,
                      onPressed: isBusy ? null : () => _confirmRoleChange(user),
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
