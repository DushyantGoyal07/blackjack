import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stream-based offline detection — single source of truth for the entire app.
/// Emits `true` when the device has no connectivity.
final isOfflineProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
        (results) => results.every((r) => r == ConnectivityResult.none),
      );
});

/// Convenience synchronous read: returns the last known offline state.
/// Defaults to `false` (assume online) while the stream is loading.
final isOfflineNotifierProvider = Provider<bool>((ref) {
  final async = ref.watch(isOfflineProvider);
  return async.valueOrNull ?? false;
});
