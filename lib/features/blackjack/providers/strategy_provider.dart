import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/enums/action_type.dart';

/// Tracks which strategy table tab is currently active.
final activeStrategyTabProvider =
    StateProvider<StrategyTableType>((ref) => StrategyTableType.hard);
