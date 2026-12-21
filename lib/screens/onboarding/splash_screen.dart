import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';

/// Shown on startup while AuthProvider restores onboarding state and any saved session.
/// If a saved session fails to restore due to a network/server issue (not 401),
/// offers Retry or Continue as guest without clearing the stored tokens.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.errorMessage,
    this.onRetry,
    this.onContinueAsGuest,
  });

  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      strong: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogoTile(
                    size: AppSpace.xxl * 2 + AppSpace.l,
                    padding: AppSpace.s,
                    radius: AppRadius.large,
                  ),
                  const SizedBox(height: AppSpace.l),
                  Text(
                    'IbnSina Pharma',
                    style: AppText.display.copyWith(color: AppColors.primary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpace.xl),
                  if (errorMessage == null)
                    const CircularProgressIndicator()
                  else
                    Container(
                      width: double.infinity,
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
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            color: AppColors.primary,
                            size: AppSpace.xxl,
                          ),
                          const SizedBox(height: AppSpace.m),
                          Text(
                            'Could not restore your session',
                            style: AppText.heading,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpace.s),
                          Text(
                            errorMessage!,
                            style: AppText.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpace.l),
                          AppButton(
                            label: 'Try again',
                            onPressed: onRetry,
                          ),
                          const SizedBox(height: AppSpace.m),
                          AppButton(
                            label: 'Continue as guest',
                            variant: AppButtonVariant.secondary,
                            onPressed: onContinueAsGuest,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
