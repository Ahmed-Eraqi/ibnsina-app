import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/soft_surface.dart';
import 'register_screen.dart';

/// Login screen with the app's only glass-style card on the strong ambient background.
/// Works both right after Onboarding ([fromOnboarding] = true) and when pushed from
/// Guest mode ([fromOnboarding] = false), returning `true` on customer login so F3a
/// can resume guest actions like "+ Add to cart".
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.fromOnboarding = false,
  });

  final bool fromOnboarding;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      final user = await auth.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (!widget.fromOnboarding) {
        if (user.isAdmin) {
          // Clear any pushed guest routes so the root AdminShell appears immediately.
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else {
          // Return true so callers (e.g. guest "+ Add to cart") can continue seamlessly.
          Navigator.of(context).pop(true);
        }
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Could not sign in. Please try again.';
      });
    }
  }

  void _onSkip() {
    if (widget.fromOnboarding) {
      context.read<AuthProvider>().skipPostOnboardingLogin();
    } else {
      Navigator.of(context).pop(false);
    }
  }

  Future<void> _openRegister() async {
    final registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(fromOnboarding: widget.fromOnboarding),
      ),
    );

    if (!mounted) return;
    if (!widget.fromOnboarding && registered == true) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      strong: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (!widget.fromOnboarding) ...[
                      SoftIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      const SizedBox(width: AppSpace.m),
                    ],
                    const AppLogoTile(),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: Text(
                        'IbnSina Pharma',
                        style: AppText.heading.copyWith(
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xxl),
                Text('Welcome back', style: AppText.title),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Sign in to order and track your deliveries.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.l),
                // Glass card: translucent white + thin white border, no blur filter.
                Container(
                  padding: const EdgeInsets.all(AppSpace.l),
                  decoration: BoxDecoration(
                    color: AppColors.glassFill,
                    borderRadius: AppRadius.largeBorder,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Email',
                          controller: _emailController,
                          hintText: 'name@example.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                          enabled: !_isSubmitting,
                        ),
                        const SizedBox(height: AppSpace.m),
                        AppTextField(
                          label: 'Password',
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          validator: Validators.loginPassword,
                          enabled: !_isSubmitting,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: AppSpace.m),
                          _ErrorBanner(message: _errorMessage!),
                        ],
                        const SizedBox(height: AppSpace.l),
                        AppButton(
                          label: 'Sign in',
                          isLoading: _isSubmitting,
                          onPressed: _isSubmitting ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.m),
                Center(
                  child: TextButton(
                    onPressed: _isSubmitting ? null : _onSkip,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSpace.touchTarget * 2,
                        AppSpace.touchTarget,
                      ),
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(
                      'Skip and browse products',
                      style: AppText.label.copyWith(color: AppColors.primary),
                    ),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: _isSubmitting ? null : _openRegister,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSpace.touchTarget * 2,
                        AppSpace.touchTarget,
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        text: 'New here? ',
                        style: AppText.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: 'Create account',
                            style: AppText.bodyStrong.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: const BoxDecoration(
        color: AppColors.lowBg,
        borderRadius: AppRadius.mediumBorder,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: AppSpace.l + AppSpace.xs,
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(
              message,
              style: AppText.caption.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
