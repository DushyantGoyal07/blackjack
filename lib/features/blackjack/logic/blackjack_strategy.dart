import '../domain/enums/action_type.dart';

/// Pure Dart blackjack basic strategy engine.
/// Implements 4–8 deck, dealer hits soft 17 (H17) rules.
class BlackjackStrategy {
  BlackjackStrategy._();

  // ── Hard Totals table ─────────────────────────────────────────────────────
  // Rows: player total 8..17+
  // Cols: dealer upcard 2..10, A(11)
  // H = Hit, S = Stand, D = Double, P = Split
  static const Map<int, List<ActionType>> _hardTable = {
    // 17+ always stand
    17: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
    ],
    16: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    15: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    14: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    13: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    12: [
      ActionType.hit,
      ActionType.hit,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    11: [
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
    ],
    10: [
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
    ],
    9: [
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    8: [
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
  };

  // ── Soft Totals table ─────────────────────────────────────────────────────
  // Key: the non-Ace card value (2..9). A+9=soft 20, A+2=soft 13
  static const Map<int, List<ActionType>> _softTable = {
    // A+9 (soft 20): always stand
    9: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
    ],
    // A+8 (soft 19)
    8: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.double,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
    ],
    // A+7 (soft 18)
    7: [
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.stand,
      ActionType.stand,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // A+6 (soft 17)
    6: [
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // A+5 (soft 16)
    5: [
      ActionType.hit,
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // A+4 (soft 15)
    4: [
      ActionType.hit,
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // A+3 (soft 14)
    3: [
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // A+2 (soft 13)
    2: [
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
  };

  // ── Pairs table ───────────────────────────────────────────────────────────
  // Key: card blackjack value (2..11 where A=11)
  static const Map<int, List<ActionType>> _pairTable = {
    // A-A
    11: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
    ],
    // 10-10
    10: [
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
      ActionType.stand,
    ],
    // 9-9
    9: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.stand,
      ActionType.split,
      ActionType.split,
      ActionType.stand,
      ActionType.stand,
    ],
    // 8-8
    8: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
    ],
    // 7-7
    7: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // 6-6
    6: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // 5-5 (treat as hard 10)
    5: [
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.double,
      ActionType.hit,
      ActionType.hit,
    ],
    // 4-4
    4: [
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.split,
      ActionType.split,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // 3-3
    3: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
    // 2-2
    2: [
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.split,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
      ActionType.hit,
    ],
  };

  /// Returns the dealer upcard column index (0-based) for [dealerUpcard].
  /// dealerUpcard: 2..11 (Ace = 11).
  static int _dealerIndex(int dealerUpcard) {
    // cols: 2,3,4,5,6,7,8,9,10,A(11) → indices 0..9
    return dealerUpcard - 2;
  }

  /// Returns the correct basic strategy action.
  ///
  /// [playerTotal] — hard total or pair card value.
  /// [dealerUpcard] — 2..11 (Ace = 11).
  static ActionType getCorrectAction({
    required int playerTotal,
    required HandType handType,
    required int dealerUpcard,
    int? pairCardValue,
  }) {
    final colIdx = _dealerIndex(dealerUpcard);
    if (colIdx < 0 || colIdx > 9) return ActionType.hit;

    switch (handType) {
      case HandType.pair:
        final pv = pairCardValue ?? playerTotal;
        final row = _pairTable[pv];
        if (row == null) return ActionType.hit;
        return row[colIdx];

      case HandType.soft:
        // playerTotal here is the non-Ace value (2..9)
        final row = _softTable[playerTotal];
        if (row == null) return ActionType.stand;
        return row[colIdx];

      case HandType.hard:
        final clamped = playerTotal.clamp(8, 17);
        final row = _hardTable[clamped];
        if (row == null) return ActionType.hit;
        return row[colIdx];
    }
  }

  /// Returns a human-readable explanation for the given play.
  static String getExplanation(
    ActionType action,
    int playerTotal,
    HandType handType,
    int dealerUpcard,
  ) {
    final dealerStr = dealerUpcard == 11 ? 'Ace' : '$dealerUpcard';
    final handStr = handType == HandType.soft
        ? 'soft ${playerTotal + 10}'
        : handType == HandType.pair
            ? 'a pair of ${playerTotal}s'
            : 'hard $playerTotal';

    switch (action) {
      case ActionType.hit:
        return 'With $handStr vs dealer $dealerStr, you don\'t have enough '
            'to stand profitably. Taking another card gives you the best '
            'chance to improve your hand.';
      case ActionType.stand:
        return 'With $handStr vs dealer $dealerStr, the dealer is likely to '
            'bust. Let them take the risk — standing preserves your advantage.';
      case ActionType.double:
        return 'With $handStr vs dealer $dealerStr, this is a prime doubling '
            'situation. You\'re in a strong position to win with one more card, '
            'so maximising your bet here is the right play.';
      case ActionType.split:
        return 'Splitting $handStr vs dealer $dealerStr gives you two '
            'independent hands, each with a strong starting position. '
            'Always split this pair in this situation.';
    }
  }
}
