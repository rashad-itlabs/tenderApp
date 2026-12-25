import 'package:flutter/widgets.dart';

/// [child] ekrana çıxanda [onShown] bir dəfə çağırılır (tətbiqin hadisələri üçün).
class OnShown extends StatefulWidget {
  const OnShown({super.key, required this.onShown, required this.child});

  final VoidCallback onShown;
  final Widget child;

  @override
  State<OnShown> createState() => _OnShownState();
}

class _OnShownState extends State<OnShown> {
  @override
  void initState() {
    super.initState();
    widget.onShown();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
