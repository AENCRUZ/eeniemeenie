import 'package:flutter/material.dart';

import '../core/motion.dart';

/// Fades and lifts [child] into place once, when it first appears, starting
/// [index] × [Motion.staggerStep] later than the first item.
///
/// Only the first [Motion.staggerMax] items are delayed; later ones get the
/// same delay as the last, so long lists never drag. Rebuilding the parent does
/// not replay it (the animation belongs to this widget's State), and with
/// reduced motion the child is shown at once.
class StaggerIn extends StatefulWidget {
  const StaggerIn({super.key, required this.index, required this.child, this.leadIn = Duration.zero});

  final int index;

  /// Extra wait before the first item, e.g. so a reveal starts after the page slide has mostly finished.
  final Duration leadIn;
  final Widget child;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final steps = widget.index.clamp(0, Motion.staggerMax - 1);
    final delay = widget.leadIn + Motion.staggerStep * steps;
    final total = delay + Motion.medium;
    _controller = AnimationController(vsync: this, duration: total);
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(delay.inMilliseconds / total.inMilliseconds, 1, curve: Motion.enter),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only readable here, not in initState.
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _progress.value,
        child: Transform.translate(offset: Offset(0, (1 - _progress.value) * Motion.staggerRise), child: child),
      ),
    );
  }
}
