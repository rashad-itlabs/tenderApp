import 'dart:async';

import 'package:flutter/foundation.dart';

/// Stream-i [Listenable]-ə çevirir (`GoRouter.refreshListenable` üçün).
class RouterRefreshStream extends ChangeNotifier {
  RouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
