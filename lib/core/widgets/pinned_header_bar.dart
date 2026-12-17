import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';
import 'gradient_header.dart';

/// Başlığı siyahı ilə birlikdə sürüşən ekranlar üçün: başlıq yuxarı gedəndə status barı
/// örtən, ekranın adını və əməliyyatlarını saxlayan sabit zolaq yaranır.
class PinnedHeaderBar extends StatefulWidget {
  const PinnedHeaderBar({super.key, required this.title, this.actions = const [], required this.child});

  final String title;
  final List<Widget> actions;

  /// [GradientHeader] ilə başlayan şaquli siyahı.
  final Widget child;

  @override
  State<PinnedHeaderBar> createState() => _PinnedHeaderBarState();
}

class _PinnedHeaderBarState extends State<PinnedHeaderBar> {
  /// Əvvəlcə fon sürüşən adı örtür, sonra zolağın öz adı yaranır: ikisi üst-üstə düşmür.
  static const double _start = 4;
  static const double _covered = 24;
  static const double _end = 48;

  final _offset = ValueNotifier<double>(0);

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      // Zolaq tam görünəndən sonrakı sürüşmə onu yenidən çəkdirmir.
      _offset.value = n.metrics.pixels.clamp(_start, _end);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: ValueListenableBuilder(
            valueListenable: _offset,
            builder: (context, offset, content) => offset <= _start
                ? const SizedBox.shrink()
                : IgnorePointer(
                    ignoring: offset < _end,
                    child: Opacity(
                      opacity: ((offset - _start) / (_covered - _start)).clamp(0, 1),
                      child: _background(
                        Opacity(opacity: ((offset - _covered) / (_end - _covered)).clamp(0, 1), child: content),
                      ),
                    ),
                  ),
            child: _content(context),
          ),
        ),
      ],
    );
  }

  Widget _background(Widget content) => DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Color(0x330F235F), blurRadius: 16, offset: Offset(0, 4))],
        ),
        child: GradientHeader(
          rounded: false,
          padding: const EdgeInsets.only(left: AppSpacing.page, right: 16),
          child: content,
        ),
      );

  Widget _content(BuildContext context) => SizedBox(
        height: 54,
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge?.copyWith(color: AppPalette.onHeader),
              ),
            ),
            for (final a in widget.actions) ...[const SizedBox(width: 8), a],
          ],
        ),
      );
}
