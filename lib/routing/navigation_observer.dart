import 'package:flutter/material.dart';
import '../utils/logger_service.dart';

class AppNavigationObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    Log.i('Navigation [Push]: ${route.settings.name ?? 'unknown'} (from ${previousRoute?.settings.name ?? 'root'})');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    Log.i('Navigation [Pop]: ${route.settings.name ?? 'unknown'} (back to ${previousRoute?.settings.name ?? 'root'})');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    Log.i('Navigation [Replace]: ${oldRoute?.settings.name ?? 'unknown'} with ${newRoute?.settings.name ?? 'unknown'}');
  }
}
