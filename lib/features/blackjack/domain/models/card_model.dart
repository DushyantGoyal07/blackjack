import 'dart:math';

/// The four card suits.
enum Suit { hearts, diamonds, clubs, spades }

/// Represents a single playing card.
class CardModel {
  const CardModel({required this.faceValue, required this.suit});

  /// Face value: 2–14, where 11=J, 12=Q, 13=K, 14=A.
  final int faceValue;
  final Suit suit;

  /// Display string shown on the card face.
  String get displayValue {
    switch (faceValue) {
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      case 14:
        return 'A';
      default:
        return '$faceValue';
    }
  }

  /// Suit symbol.
  String get suitSymbol {
    switch (suit) {
      case Suit.hearts:
        return '♥';
      case Suit.diamonds:
        return '♦';
      case Suit.clubs:
        return '♣';
      case Suit.spades:
        return '♠';
    }
  }

  /// True for hearts/diamonds (red suits).
  bool get isRed => suit == Suit.hearts || suit == Suit.diamonds;

  /// Blackjack numeric value.
  /// J, Q, K → 10. Ace → 11 (caller handles hard/soft by subtracting 10).
  int get blackjackValue {
    if (faceValue >= 11 && faceValue <= 13) return 10;
    if (faceValue == 14) return 11;
    return faceValue;
  }

  /// Generate a random card.
  static CardModel random([Random? rng]) {
    final r = rng ?? Random();
    final faceValue = r.nextInt(13) + 2; // 2..14
    final suit = Suit.values[r.nextInt(4)];
    return CardModel(faceValue: faceValue, suit: suit);
  }

  /// Generate a card with a specific face value.
  static CardModel withValue(int faceValue, [Random? rng]) {
    final r = rng ?? Random();
    final suit = Suit.values[r.nextInt(4)];
    return CardModel(faceValue: faceValue, suit: suit);
  }
}
