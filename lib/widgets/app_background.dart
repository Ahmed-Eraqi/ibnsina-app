import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';

/// Shared ambient background used behind every screen.
/// Set [strong] to true only on onboarding, login, and splash (logo colors).
/// Everywhere else uses the soft blue-only washes, fixed behind scrolling content.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.strong = false,
  });

  final Widget child;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final washes =
        strong ? AppGradients.ambientStrong : AppGradients.ambientSoft;

    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final gradient in washes)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: gradient),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
