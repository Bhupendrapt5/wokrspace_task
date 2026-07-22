import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a [Stream] (here, a Bloc's state stream) into a [Listenable] so
/// `GoRouter`'s `refreshListenable` re-evaluates `redirect` whenever the
/// stream emits, not just on explicit navigation.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
