import 'package:flutter/material.dart';

import '../../../theme/bjt_colors.dart';
import '../domain/models/card_model.dart';

/// A rendered playing card — either face-up or face-down.
class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    this.card,
    this.isFaceDown = false,
    this.width = 72,
    this.height = 100,
    this.rotationAngle = 0.0,
    this.fontSize = 20,
  });

  /// Null → renders face-down automatically.
  final CardModel? card;
  final bool isFaceDown;
  final double width;
  final double height;
  final double rotationAngle;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotationAngle,
      child: isFaceDown || card == null ? _faceDown() : _faceUp(card!),
    );
  }

  Widget _faceUp(CardModel c) {
    final suitColor =
        c.isRed ? const Color(0xFFCC2222) : const Color(0xFF111111);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Top-left value + suit
          Positioned(
            top: 6,
            left: 8,
            child: Column(
              children: [
                Text(
                  c.displayValue,
                  style: TextStyle(
                    color: suitColor,
                    fontSize: fontSize * 0.65,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                Text(
                  c.suitSymbol,
                  style: TextStyle(
                    color: suitColor,
                    fontSize: fontSize * 0.55,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          // Center large symbols
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c.displayValue,
                  style: TextStyle(
                    color: suitColor,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Text(
                  c.suitSymbol,
                  style: TextStyle(
                    color: suitColor,
                    fontSize: fontSize * 0.9,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          // Bottom-right (rotated)
          Positioned(
            bottom: 6,
            right: 8,
            child: Transform.rotate(
              angle: 3.14159,
              child: Column(
                children: [
                  Text(
                    c.displayValue,
                    style: TextStyle(
                      color: suitColor,
                      fontSize: fontSize * 0.65,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  Text(
                    c.suitSymbol,
                    style: TextStyle(
                      color: suitColor,
                      fontSize: fontSize * 0.55,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _faceDown() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: BjtColors.brandGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'TB',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
