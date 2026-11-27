import 'package:flutter/material.dart';

import '../core/motion.dart';

/// Gives a tappable widget a small "press" effect: it shrinks to [pressedScale]
/// while a finger is down and springs back on release.
///
/// Every button in the app uses the same values (see [Motion]), so they all feel
/// alike. It only listens to raw pointer events, so it never competes with the
/// button's own tap handling, ripple or semantics. With [enabled] false (a
/// disabled button) or reduced motion, it does nothing.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed == pressed || !mounted) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || Motion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? Motion.pressedScale : 1,
        duration: _pressed ? Motion.short : Motion.pressRelease,
        curve: _pressed ? Motion.enter : Motion.spring,
        child: widget.child,
      ),
    );
  }
}
