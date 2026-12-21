import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import 'press_bounce.dart';
import 'soft_surface.dart';

/// Quantity stepper with guaranteed 48x48 tap targets and micro-haptics.
/// Keeps `-` enabled whenever [quantity] > 1 (even if stock dropped below cart quantity)
/// and disables `+` once [quantity] reaches or exceeds [maxStock].
class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.maxStock,
    required this.onChanged,
    this.enabled = true,
    this.compact = false,
  });

  final int quantity;
  final int maxStock;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final canDecrement = enabled && quantity > 1;
    final canIncrement = enabled && quantity < maxStock;
    final visualSize = compact ? 34.0 : 44.0;
    final valueStyle = compact ? AppText.bodyStrong : AppText.heading;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PressBounce(
          enabled: canDecrement,
          child: SoftIconButton(
            icon: Icons.remove_rounded,
            tooltip: 'Decrease quantity',
            visualSize: visualSize,
            onPressed: canDecrement
                ? () {
                    HapticFeedback.lightImpact();
                    onChanged(quantity - 1);
                  }
                : null,
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: compact ? AppSpace.xl : AppSpace.xxl,
          ),
          child: Text(
            '$quantity',
            style: valueStyle,
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ),
        PressBounce(
          enabled: canIncrement,
          child: SoftIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Increase quantity',
            visualSize: visualSize,
            onPressed: canIncrement
                ? () {
                    HapticFeedback.lightImpact();
                    onChanged(quantity + 1);
                  }
                : null,
          ),
        ),
      ],
    );
  }
}
