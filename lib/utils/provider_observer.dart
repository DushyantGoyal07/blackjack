import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logger_service.dart';

class AppObserver extends ProviderObserver {
  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    Log.d('Provider [${provider.name ?? provider.runtimeType}] initialized with: $value');
  }

  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    Log.d('Provider [${provider.name ?? provider.runtimeType}] disposed');
  }

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    Log.d('Provider [${provider.name ?? provider.runtimeType}] updated:\n  From: $previousValue\n  To:   $newValue');
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    Log.e(
      'Provider [${provider.name ?? provider.runtimeType}] failed',
      error,
      stackTrace,
    );
  }
}
