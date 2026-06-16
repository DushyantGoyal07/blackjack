import 'package:flutter/material.dart';

import '../../../theme/bjt_colors.dart';
import '../../../theme/bjt_text_styles.dart';

/// Full-width pill gradient button used throughout the Blackjack Teacher app.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 54,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final double height;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: enabled
                ? BjtColors.brandGradient
                : const LinearGradient(
                    colors: [BjtColors.textMuted, BjtColors.textMuted],
                  ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: BjtColors.accentPink.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(label, style: BjtTextStyles.buttonLabel),
        ),
      ),
    );
  }
}
