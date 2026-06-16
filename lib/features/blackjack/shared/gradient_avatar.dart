import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bjt_colors.dart';

/// Circular avatar displaying initials with an optional gradient or flat bg.
class GradientAvatar extends StatelessWidget {
  const GradientAvatar({
    super.key,
    required this.initials,
    this.radius = 28,
    this.useGradient = true,
    this.flatColor,
    this.fontSize,
  });

  final String initials;
  final double radius;
  final bool useGradient;
  final Color? flatColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: useGradient ? BjtColors.brandGradient : null,
        color: useGradient ? null : (flatColor ?? BjtColors.surfaceElevated),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.spaceGrotesk(
          fontSize: fontSize ?? radius * 0.65,
          fontWeight: FontWeight.w700,
          color: BjtColors.textPrimary,
        ),
      ),
    );
  }
}
