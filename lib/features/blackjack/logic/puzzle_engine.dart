import 'dart:math';

import '../domain/enums/action_type.dart';
import '../domain/models/card_model.dart';
import '../domain/models/puzzle_state.dart';
import 'blackjack_strategy.dart';
import 'xp_system.dart';

/// Generates and manages blackjack puzzles for a session.
class PuzzleEngine {
  PuzzleEngine({
    required this.isPro,
    this.isGuest = false,
    int dailyUsed = 0,
    int guestUsed = 0,
  })  : _dailyUsed = dailyUsed,
        _guestUsed = guestUsed;

  final bool isPro;
  final bool isGuest;
  int _dailyUsed;
  int _guestUsed;
  final _rng = Random();

  static const int _freeLimit = 30;
  static const int _guestLimit = 3;

  /// True when the current user's daily limit is reached.
  bool get isLimitReached {
    if (isGuest) return _guestUsed >= _guestLimit;
    return !isPro && _dailyUsed >= _freeLimit;
  }

  /// True specifically because the guest cap was hit (vs the free-tier cap).
  bool get isGuestLimitReached => isGuest && _guestUsed >= _guestLimit;

  int get dailyUsed => _dailyUsed;

  /// Generates a fresh [PuzzleState] for the next round.
  /// Carries over session stats from [previous] if supplied.
  PuzzleState generate({PuzzleState? previous}) {
    final dealer = _randomDealerCard();
    final (playerCards, handType, playerTotal, pairCardValue) = _randomHand();

    final correct = BlackjackStrategy.getCorrectAction(
      playerTotal: playerTotal,
      handType: handType,
      dealerUpcard: dealer.blackjackValue,
      pairCardValue: pairCardValue,
    );

    return PuzzleState(
      dealerUpcard: dealer,
      playerCards: playerCards,
      handType: handType,
      playerTotal: playerTotal,
      correctAction: correct,
      sessionStreak: previous?.sessionStreak ?? 0,
      correctCount: previous?.correctCount ?? 0,
      totalCount: previous?.totalCount ?? 0,
      isAnswered: false,
      answerStartTime: DateTime.now(),
    );
  }

  /// Records the player's [chosen] action and returns an updated [PuzzleState].
  PuzzleState submitAnswer(PuzzleState state, ActionType chosen) {
    if (state.isAnswered) return state;

    _dailyUsed++;
    if (isGuest) _guestUsed++;

    final wasCorrect = chosen == state.correctAction;
    final elapsed = state.answerStartTime != null
        ? DateTime.now().difference(state.answerStartTime!).inSeconds
        : 999;

    int xp = 0;
    if (wasCorrect) {
      xp = XpSystem.correctXp;
      if (elapsed <= 5) xp += XpSystem.speedBonusXp;
    }

    return state.copyWith(
      isAnswered: true,
      chosenAction: chosen,
      xpEarned: xp,
      sessionStreak: wasCorrect ? state.sessionStreak + 1 : 0,
      correctCount: wasCorrect ? state.correctCount + 1 : state.correctCount,
      totalCount: state.totalCount + 1,
    );
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  CardModel _randomDealerCard() {
    // Dealer shows any card 2–A (face-value 2–14)
    final fv = _rng.nextInt(13) + 2;
    return CardModel.withValue(fv, _rng);
  }

  /// Returns (playerCards, handType, playerTotal, pairCardValue?).
  (List<CardModel>, HandType, int, int?) _randomHand() {
    final type = HandType.values[_rng.nextInt(3)];

    switch (type) {
      case HandType.pair:
        // Pick a pair value: A=14, 2..10 → matching pair
        final pairFV = _pairedFaceValue();
        final c1 = CardModel.withValue(pairFV, _rng);
        // Second card: same numeric value, different suit
        final c2 = _differentSuit(pairFV, c1.suit);
        return ([c1, c2], HandType.pair, c1.blackjackValue, c1.blackjackValue);

      case HandType.soft:
        // A + 2..9
        final other = _rng.nextInt(8) + 2; // 2..9
        final ace = CardModel.withValue(14, _rng);
        final card2 = CardModel.withValue(other, _rng);
        return ([ace, card2], HandType.soft, other, null);

      case HandType.hard:
        // Target total 8..16 (interesting range for hitting/standing)
        final total = _rng.nextInt(9) + 8; // 8..16
        final (c1, c2) = _twoCardsForHardTotal(total);
        return ([c1, c2], HandType.hard, total, null);
    }
  }

  int _pairedFaceValue() {
    // Values that create distinct blackjack pairs:
    // 2..9 → face pairs, 10 → 10-10, 14 → A-A
    final options = [2, 3, 4, 5, 6, 7, 8, 9, 10, 14];
    return options[_rng.nextInt(options.length)];
  }

  CardModel _differentSuit(int faceValue, Suit exclude) {
    final suits = Suit.values.where((s) => s != exclude).toList();
    final s = suits[_rng.nextInt(suits.length)];
    return CardModel(faceValue: faceValue, suit: s);
  }

  (CardModel, CardModel) _twoCardsForHardTotal(int total) {
    // Pick c1 in range [2, min(10, total-2)]
    final maxC1 = (total - 2).clamp(2, 10);
    final c1Val = _rng.nextInt(maxC1 - 2 + 1) + 2;
    final c2Val = total - c1Val;
    final c1 = CardModel.withValue(c1Val, _rng);
    final c2 = CardModel.withValue(c2Val, _rng);
    return (c1, c2);
  }
}
