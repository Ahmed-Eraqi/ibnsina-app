import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/input_formatters.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/press_bounce.dart';

/// Active tab shown in the unified Auth screen.
enum AuthTab { signIn, signUp }

/// Typed outcome returned when [LoginScreen] is pushed from inside the app.
enum AuthResult { authenticated, browseHome, cancelled }

/// Unified Auth screen combining Sign In and Sign Up inside a blue gradient
/// brand header and a full-bleed white rounded sheet with sliding segmented tabs.
///
/// Works both on first launch after Onboarding ([fromOnboarding] = true) and when
/// pushed from Guest mode ([fromOnboarding] = false), returning an [AuthResult]
/// so callers know whether to resume an action, switch to Home, or stay put.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.fromOnboarding = false,
    this.initialTab = AuthTab.signIn,
  });

  final bool fromOnboarding;
  final AuthTab initialTab;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _signInFormKey = GlobalKey<FormState>();
  final _signUpFormKey = GlobalKey<FormState>();

  // Sign In controllers & focus nodes
  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  final _signInPasswordFocus = FocusNode();

  // Sign Up controllers & focus nodes
  final _fullNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpEmailFocus = FocusNode();
  final _signUpPhoneFocus = FocusNode();
  final _signUpPasswordFocus = FocusNode();

  late AuthTab _activeTab;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  void dispose() {
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signInPasswordFocus.dispose();

    _fullNameController.dispose();
    _signUpEmailController.dispose();
    _phoneController.dispose();
    _signUpPasswordController.dispose();
    _signUpEmailFocus.dispose();
    _signUpPhoneFocus.dispose();
    _signUpPasswordFocus.dispose();
    super.dispose();
  }

  void _selectTab(AuthTab next) {
    if (_isSubmitting || _activeTab == next) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() {
      _activeTab = next;
      // Clear stale API errors when switching between Sign In and Sign Up.
      _errorMessage = null;
    });
  }

  Future<void> _submitSignIn() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting || !_signInFormKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      final user = await auth.login(
        email: _signInEmailController.text,
        password: _signInPasswordController.text,
      );

      if (!mounted) return;

      if (!widget.fromOnboarding) {
        if (user.isAdmin) {
          // Clear any pushed guest routes so the root AdminShell appears immediately.
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else {
          Navigator.of(context).pop(AuthResult.authenticated);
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

  Future<void> _submitSignUp() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting || !_signUpFormKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await context.read<AuthProvider>().register(
            fullName: _fullNameController.text,
            email: _signUpEmailController.text,
            password: _signUpPasswordController.text,
            phone: _phoneController.text,
          );

      if (!mounted) return;

      if (!widget.fromOnboarding) {
        Navigator.of(context).pop(AuthResult.authenticated);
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
        _errorMessage = 'Could not create your account. Please try again.';
      });
    }
  }

  void _onSkipToBrowse() {
    FocusScope.of(context).unfocus();
    if (widget.fromOnboarding) {
      context.read<AuthProvider>().skipPostOnboardingLogin();
    } else {
      Navigator.of(context).pop(AuthResult.browseHome);
    }
  }

  void _onBack() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(AuthResult.cancelled);
  }

  @override
  Widget build(BuildContext context) {
    final isSignIn = _activeTab == AuthTab.signIn;
    final subtitle = isSignIn
        ? 'Sign in to manage your cart and orders'
        : 'Create an account to shop and track orders';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Scaffold(
          backgroundColor: AppColors.surface,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              // Overscroll backing: blue gradient behind the top bounce, solid white behind the bottom bounce.
              const Positioned.fill(
                child: Column(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                        ),
                        child: SizedBox.expand(),
                      ),
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: AppColors.surface,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            gradient: AppGradients.primary,
                          ),
                          child: Stack(
                            children: [
                              // Subtle sky wash matching the preview's gradient header glow.
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        center: const Alignment(0.84, -0.76),
                                        radius: 0.9,
                                        colors: [
                                          AppColors.sky.withValues(alpha: 0.20),
                                          AppColors.sky.withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHeader(subtitle),
                                  Expanded(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(AppRadius.large),
                                        ),
                                      ),
                                      child: SafeArea(
                                        top: false,
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            AppSpace.l,
                                            AppSpace.l,
                                            AppSpace.l,
                                            AppSpace.xl,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              _AuthTabSwitcher(
                                                activeTab: _activeTab,
                                                onSelected: _selectTab,
                                              ),
                                              const SizedBox(
                                                height: AppSpace.l,
                                              ),
                                              if (isSignIn)
                                                _buildSignInForm()
                                              else
                                                _buildSignUpForm(),
                                              const SizedBox(
                                                height: AppSpace.s,
                                              ),
                                              _buildSkipButton(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String subtitle) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        child: Column(
          children: [
            if (!widget.fromOnboarding)
              Align(
                alignment: Alignment.centerLeft,
                child: _HeaderBackButton(onTap: _onBack),
              )
            else
              const SizedBox(height: AppSpace.m),
            const AppLogoTile(
              size: 76,
              padding: AppSpace.s,
              radius: AppRadius.medium,
            ),
            const SizedBox(height: AppSpace.m),
            Text(
              'IbnSina Pharma',
              style: AppText.title.copyWith(color: AppColors.surface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              subtitle,
              style: AppText.body.copyWith(
                color: AppColors.surface.withValues(alpha: 0.90),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Form(
      key: _signInFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email',
            controller: _signInEmailController,
            hintText: 'Enter your email',
            prefixIcon: const Icon(
              Icons.mail_outline_rounded,
              color: AppColors.textSecondary,
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _signInPasswordFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpace.m),
          AppTextField(
            label: 'Password',
            controller: _signInPasswordController,
            focusNode: _signInPasswordFocus,
            hintText: 'Enter your password',
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.textSecondary,
            ),
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            validator: Validators.loginPassword,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _submitSignIn(),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: AppSpace.m),
            _ErrorBanner(message: _errorMessage!),
          ],
          const SizedBox(height: AppSpace.l),
          AppButton(
            label: 'Sign In',
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submitSignIn,
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    return Form(
      key: _signUpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Full name',
            controller: _fullNameController,
            hintText: 'Enter your name',
            prefixIcon: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.textSecondary,
            ),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            validator: Validators.fullName,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _signUpEmailFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpace.m),
          AppTextField(
            label: 'Email',
            controller: _signUpEmailController,
            focusNode: _signUpEmailFocus,
            hintText: 'Enter your email',
            prefixIcon: const Icon(
              Icons.mail_outline_rounded,
              color: AppColors.textSecondary,
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _signUpPhoneFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpace.m),
          AppTextField(
            label: 'Phone (optional)',
            controller: _phoneController,
            focusNode: _signUpPhoneFocus,
            hintText: 'Enter your phone number',
            prefixIcon: const Icon(
              Icons.phone_outlined,
              color: AppColors.textSecondary,
            ),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [PhoneInputFormatter()],
            validator: Validators.optionalPhone,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _signUpPasswordFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpace.m),
          AppTextField(
            label: 'Password',
            controller: _signUpPasswordController,
            focusNode: _signUpPasswordFocus,
            hintText: 'Create a strong password',
            helperText:
                '8-100 characters with uppercase, lowercase, a number, and a symbol.',
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.textSecondary,
            ),
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            validator: Validators.registerPassword,
            enabled: !_isSubmitting,
            onFieldSubmitted: (_) => _submitSignUp(),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: AppSpace.m),
            _ErrorBanner(message: _errorMessage!),
          ],
          const SizedBox(height: AppSpace.l),
          AppButton(
            label: 'Create account',
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submitSignUp,
          ),
        ],
      ),
    );
  }

  Widget _buildSkipButton() {
    return Center(
      child: TextButton(
        onPressed: _isSubmitting ? null : _onSkipToBrowse,
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppSpace.touchTarget * 2,
            AppSpace.touchTarget,
          ),
          foregroundColor: AppColors.primary,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.fullBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Skip and browse products',
              style: AppText.label.copyWith(color: AppColors.primary),
            ),
            const SizedBox(width: AppSpace.xs),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBackButton extends StatelessWidget {
  const _HeaderBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: Tooltip(
        message: 'Back',
        child: Container(
          width: AppSpace.touchTarget,
          height: AppSpace.touchTarget,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.fullBorder,
            boxShadow: AppShadows.card,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.fullBorder,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.fullBorder,
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthTabSwitcher extends StatelessWidget {
  const _AuthTabSwitcher({
    required this.activeTab,
    required this.onSelected,
  });

  final AuthTab activeTab;
  final ValueChanged<AuthTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final isSignIn = activeTab == AuthTab.signIn;

    return Container(
      height: AppSpace.touchTarget,
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.fullBorder,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment:
                isSignIn ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.fullBorder,
                  boxShadow: AppShadows.card,
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _SegmentLabel(
                  label: 'Sign In',
                  selected: isSignIn,
                  onTap: () => onSelected(AuthTab.signIn),
                ),
              ),
              Expanded(
                child: _SegmentLabel(
                  label: 'Sign Up',
                  selected: !isSignIn,
                  onTap: () => onSelected(AuthTab.signUp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.fullBorder,
        child: Center(
          child: Text(
            label,
            style: (selected ? AppText.bodyStrong : AppText.label).copyWith(
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            maxLines: 1,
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
