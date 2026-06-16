import '../enums/action_type.dart';
import 'card_model.dart';

/// Immutable snapshot of a single puzzle round.
class PuzzleState {
  const PuzzleState({
    required this.dealerUpcard,
    required this.playerCards,
    required this.handType,
    required this.playerTotal,
    required this.correctAction,
    required this.sessionStreak,
    required this.correctCount,
    required this.totalCount,
    required this.isAnswered,
    this.chosenAction,
    this.xpEarned = 0,
    this.answerStartTime,
  });

  final CardModel dealerUpcard;
  final List<CardModel> playerCards;
  final HandType handType;

  /// Numeric player total for display (e.g. 16, or the pair value for pairs).
  final int playerTotal;
  final ActionType correctAction;

  // ── Session stats ─────────────────────────────────────────────────────────
  final int sessionStreak;
  final int correctCount;
  final int totalCount;

  // ── Answer state ─────────────────────────────────────────────────────────
  final bool isAnswered;
  final ActionType? chosenAction;
  final int xpEarned;

  /// Wall-clock time when the puzzle was displayed (for speed bonus).
  final DateTime? answerStartTime;

  bool get wasCorrect =>
      isAnswered && chosenAction != null && chosenAction == correctAction;

  double get accuracy =>
      totalCount == 0 ? 0 : correctCount / totalCount;

  String get handLabel {
    switch (handType) {
      case HandType.hard:
        return 'Hard $playerTotal';
      case HandType.soft:
        return 'Soft ${playerTotal + 10}';
      case HandType.pair:
        return 'Pair of ${playerCards.first.displayValue}s';
    }
  }

  int get dealerUpcardValue => dealerUpcard.blackjackValue;

  PuzzleState copyWith({
    CardModel? dealerUpcard,
    List<CardModel>? playerCards,
    HandType? handType,
    int? playerTotal,
    ActionType? correctAction,
    int? sessionStreak,
    int? correctCount,
    int? totalCount,
    bool? isAnswered,
    ActionType? chosenAction,
    int? xpEarned,
    DateTime? answerStartTime,
  }) {
    return PuzzleState(
      dealerUpcard: dealerUpcard ?? this.dealerUpcard,
      playerCards: playerCards ?? this.playerCards,
      handType: handType ?? this.handType,
      playerTotal: playerTotal ?? this.playerTotal,
      correctAction: correctAction ?? this.correctAction,
      sessionStreak: sessionStreak ?? this.sessionStreak,
      correctCount: correctCount ?? this.correctCount,
      totalCount: totalCount ?? this.totalCount,
      isAnswered: isAnswered ?? this.isAnswered,
      chosenAction: chosenAction ?? this.chosenAction,
      xpEarned: xpEarned ?? this.xpEarned,
      answerStartTime: answerStartTime ?? this.answerStartTime,
    );
  }
}
