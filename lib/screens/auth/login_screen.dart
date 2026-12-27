import 'dart:ui' show lerpDouble;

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

/// Unified Auth screen combining Sign In and Sign Up inside a keyboard-aware
/// collapsible blue gradient header, a scrollable white rounded sheet with
/// sliding segmented tabs, and a pinned bottom CTA bar that stays above the keyboard.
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

    // Only subscribe to viewInsets so unrelated MediaQuery changes do not rebuild.
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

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
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppGradients.primary),
            child: Stack(
              children: [
                // Subtle sky glow on the top-right of the gradient header.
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
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: isKeyboardOpen ? 1.0 : 0.0),
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  builder: (context, collapseT, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CollapsibleAuthHeader(
                          collapseT: collapseT,
                          showBackButton: !widget.fromOnboarding,
                          subtitle: subtitle,
                          onBack: _onBack,
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(AppRadius.large),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpace.l,
                                      AppSpace.l,
                                      AppSpace.l,
                                      AppSpace.m,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _AuthTabSwitcher(
                                          activeTab: _activeTab,
                                          onSelected: _selectTab,
                                        ),
                                        const SizedBox(height: AppSpace.l),
                                        if (isSignIn)
                                          _buildSignInForm()
                                        else
                                          _buildSignUpForm(),
                                        const SizedBox(height: AppSpace.s),
                                        _buildSkipButton(),
                                      ],
                                    ),
                                  ),
                                ),
                                _PinnedCtaBar(
                                  collapseT: collapseT,
                                  isKeyboardOpen: isKeyboardOpen,
                                  label:
                                      isSignIn ? 'Sign In' : 'Create account',
                                  isLoading: _isSubmitting,
                                  onPressed: _isSubmitting
                                      ? null
                                      : (isSignIn
                                          ? _submitSignIn
                                          : _submitSignUp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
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
            Flexible(
              child: Text(
                'Skip and browse products',
                style: AppText.label.copyWith(color: AppColors.primary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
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

/// Morphs smoothly between the expanded stacked brand header ([collapseT] = 0)
/// and the compact single-row app bar ([collapseT] = 1) when the keyboard opens.
class _CollapsibleAuthHeader extends StatelessWidget {
  const _CollapsibleAuthHeader({
    required this.collapseT,
    required this.showBackButton,
    required this.subtitle,
    required this.onBack,
  });

  static const double _expandedContentHeight = 200;
  static const double _collapsedContentHeight =
      AppSpace.s + AppSpace.touchTarget + AppSpace.s; // 64px
  static const double _expandedLogoSize = 76;
  static const double _compactLogoSize = 34;
  static const double _compactRowGap = AppSpace.m - 2; // 10px
  static const double _backCenterY = AppSpace.s + AppSpace.touchTarget / 2; // 32px
  static const double _expandedLogoCenterY = 20 + _expandedLogoSize / 2; // 58px
  static const double _expandedTitleCenterY = 122;

  final double collapseT;
  final bool showBackButton;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final contentHeight =
        lerpDouble(_expandedContentHeight, _collapsedContentHeight, collapseT)!;

    final expandedTitleStyle = AppText.title.copyWith(color: AppColors.surface);
    final compactTitleStyle =
        AppText.heading.copyWith(color: AppColors.surface);
    final titleStyle =
        TextStyle.lerp(expandedTitleStyle, compactTitleStyle, collapseT)!;

    final logoSize =
        lerpDouble(_expandedLogoSize, _compactLogoSize, collapseT)!;
    final logoPadding = lerpDouble(AppSpace.s, AppSpace.xs, collapseT)!;
    final logoRadius =
        lerpDouble(AppRadius.medium, AppSpace.m, collapseT)!;

    // Fade subtitle out early during collapse so it never clips under the sheet.
    final subtitleOpacity = (1.0 - collapseT * 1.7).clamp(0.0, 1.0);
    final subtitleTop = lerpDouble(142, 118, collapseT)!;

    return SizedBox(
      height: topInset + contentHeight,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final centerX = width / 2;

              // Keep symmetric horizontal clearance on both sides so the centered
              // compact brand row never collides with the 48x48 top-left back button.
              final safeSidePadding = showBackButton
                  ? AppSpace.l + AppSpace.touchTarget + AppSpace.s
                  : AppSpace.l;
              final maxCompactRowWidth =
                  (width - safeSidePadding * 2).clamp(120.0, width);
              final maxCompactTitleWidth =
                  (maxCompactRowWidth - _compactLogoSize - _compactRowGap)
                      .clamp(60.0, maxCompactRowWidth);

              // Measure actual compact title width so logo & title center accurately
              // across screen widths and accessibility text scales.
              final titlePainter = TextPainter(
                text: TextSpan(
                  text: 'IbnSina Pharma',
                  style: compactTitleStyle,
                ),
                maxLines: 1,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: maxCompactTitleWidth);

              final compactTitleWidth = titlePainter.width;
              final compactRowWidth =
                  _compactLogoSize + _compactRowGap + compactTitleWidth;
              final compactRowLeft = centerX - compactRowWidth / 2;

              final collapsedLogoCenterX =
                  compactRowLeft + _compactLogoSize / 2;
              final collapsedTitleCenterX = compactRowLeft +
                  _compactLogoSize +
                  _compactRowGap +
                  compactTitleWidth / 2;

              final logoCenterX =
                  lerpDouble(centerX, collapsedLogoCenterX, collapseT)!;
              final logoCenterY =
                  lerpDouble(_expandedLogoCenterY, _backCenterY, collapseT)!;

              final titleCenterX =
                  lerpDouble(centerX, collapsedTitleCenterX, collapseT)!;
              final titleCenterY =
                  lerpDouble(_expandedTitleCenterY, _backCenterY, collapseT)!;

              final titleMaxWidth = lerpDouble(
                (width - AppSpace.xl * 2).clamp(120.0, width),
                maxCompactTitleWidth,
                collapseT,
              )!;

              return Stack(
                children: [
                  if (showBackButton)
                    Positioned(
                      left: AppSpace.l,
                      top: AppSpace.s,
                      child: _HeaderBackButton(onTap: onBack),
                    ),
                  Positioned(
                    left: logoCenterX - logoSize / 2,
                    top: logoCenterY - logoSize / 2,
                    child: IgnorePointer(
                      child: AppLogoTile(
                        size: logoSize,
                        padding: logoPadding,
                        radius: logoRadius,
                      ),
                    ),
                  ),
                  Positioned(
                    left: titleCenterX,
                    top: titleCenterY,
                    child: IgnorePointer(
                      child: FractionalTranslation(
                        translation: const Offset(-0.5, -0.5),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: titleMaxWidth),
                          child: Text(
                            'IbnSina Pharma',
                            style: titleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (subtitleOpacity > 0)
                    Positioned(
                      left: AppSpace.xl,
                      right: AppSpace.xl,
                      top: subtitleTop,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: subtitleOpacity,
                          child: Text(
                            subtitle,
                            style: AppText.body.copyWith(
                              color: AppColors.surface.withValues(alpha: 0.90),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Pinned bottom action bar keeping the primary Sign In / Create account CTA
/// visible right above the keyboard (or bottom safe area when closed).
class _PinnedCtaBar extends StatelessWidget {
  const _PinnedCtaBar({
    required this.collapseT,
    required this.isKeyboardOpen,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final double collapseT;
  final bool isKeyboardOpen;
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final verticalPad = lerpDouble(AppSpace.m, AppSpace.s, collapseT)!;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
        boxShadow: AppShadows.bottomBar,
      ),
      child: SafeArea(
        top: false,
        bottom: !isKeyboardOpen,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpace.l,
            vertical: verticalPad,
          ),
          child: AppButton(
            label: label,
            isLoading: isLoading,
            onPressed: onPressed,
          ),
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
