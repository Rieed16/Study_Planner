import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Kartu dua sisi dengan animasi flip 3D pada sumbu vertikal.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.isFlipped,
    required this.front,
    required this.back,
  });

  final bool isFlipped;
  final Widget front;
  final Widget back;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.isFlipped ? 1 : 0,
  );

  late final Animation<double> _turn = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFlipped == widget.isFlipped) return;
    if (widget.isFlipped) {
      _controller.forward();
    } else {
      _controller.reverse();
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
      animation: _turn,
      builder: (context, _) {
        final angle = _turn.value * math.pi;
        final showBack = _turn.value > 0.5;
        // Kartu sedikit terangkat di tengah putaran agar terasa nyata.
        final lift = 1 + math.sin(angle) * 0.05;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            // Sisi belakang diputar setengah lingkaran agar teks tidak terbalik.
            ..rotateY(showBack ? angle - math.pi : angle),
          child: Transform.scale(
            scale: lift,
            child: showBack ? widget.back : widget.front,
          ),
        );
      },
    );
  }
}
