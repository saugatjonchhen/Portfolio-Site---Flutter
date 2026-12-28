import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/constants/app_constants.dart';
import 'page_parts.dart';

/// A page with a panel that stays in place while [content] scrolls. On narrow
/// screens the panel simply comes first.
///
/// Panel and content share one scroll view and the panel is shifted by the
/// scroll offset, so wheel, touch and keyboard scrolling work everywhere.
class SideLayout extends StatefulWidget {
  const SideLayout({
    super.key,
    required this.panelWidth,
    required this.panel,
    required this.content,
  });

  final double panelWidth;
  final Widget panel;
  final Widget content;

  @override
  State<SideLayout> createState() => _SideLayoutState();
}

class _SideLayoutState extends State<SideLayout> {
  final _panelKey = GlobalKey();

  /// A panel taller than the window first scrolls to its end, then stays.
  double _shift(ScrollController scroll) {
    if (!scroll.hasClients || !scroll.position.hasViewportDimension) return 0;
    final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return 0;
    final hidden =
        max(0.0, box.size.height - scroll.position.viewportDimension);
    return max(0.0, scroll.offset - hidden);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scroll = PrimaryScrollController.of(context);
    final wide = width >= AppConstants.wideLayout;
    if (wide && _panelKey.currentContext == null) {
      // The panel's height, and the offset when the page opens already
      // scrolled, are only known after the first layout.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }

    return Scaffold(
      body: SelectionArea(
        child: SingleChildScrollView(
          key: const PageStorageKey('page'),
          primary: true,
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1280),
              padding: EdgeInsets.symmetric(horizontal: pageMargin(width)),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedBuilder(
                          animation: scroll,
                          // Transform outermost: it stays clickable after
                          // moving outside its original box.
                          builder: (_, child) => Transform.translate(
                              offset: Offset(0, _shift(scroll)), child: child),
                          child: RepaintBoundary(
                            child: SizedBox(
                                key: _panelKey,
                                width: widget.panelWidth,
                                child: widget.panel),
                          ),
                        ),
                        const SizedBox(width: 72),
                        Expanded(child: widget.content),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [widget.panel, widget.content],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolls [target] to just below the top of the window.
void scrollToKey(GlobalKey target, {bool animate = true}) {
  final context = target.currentContext;
  if (context == null) return;
  final box = context.findRenderObject()!;
  final position = Scrollable.of(context).position;
  final offset =
      (RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset - 48)
          .clamp(position.minScrollExtent, position.maxScrollExtent);
  if (animate && !MediaQuery.disableAnimationsOf(context)) {
    position.animateTo(offset,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic);
  } else {
    position.jumpTo(offset);
  }
}

/// Follows the scroll position and reports which of [targets] is being read.
class ReadingTracker extends StatefulWidget {
  const ReadingTracker(
      {super.key, required this.targets, required this.builder});

  final List<GlobalKey> targets;
  final Widget Function(BuildContext context, int current) builder;

  @override
  State<ReadingTracker> createState() => _ReadingTrackerState();
}

class _ReadingTrackerState extends State<ReadingTracker> {
  /// Just below where [scrollToKey] stops, so a clicked item is the current
  /// one on any screen height.
  static const _line = 100.0;

  ScrollPosition? _position;
  int _current = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.of(context).position;
    if (position == _position) return;
    _position?.removeListener(_update);
    _position = position..addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    final position = _position!;
    var current = 0;
    for (final (i, key) in widget.targets.indexed) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy < _line) current = i;
    }
    // The last target can be too short to ever reach the line.
    if (position.pixels >= position.maxScrollExtent - 1) {
      current = widget.targets.length - 1;
    }
    if (current != _current) setState(() => _current = current);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _current);
}
