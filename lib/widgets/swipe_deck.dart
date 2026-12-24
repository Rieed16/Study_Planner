import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Membangun satu kartu pada tumpukan. [isTop] menandai kartu yang aktif.
typedef DeckCardBuilder = Widget Function(
  BuildContext context,
  int index,
  bool isTop,
);

/// Mengendalikan [SwipeDeck] dari tombol di luar tumpukan.
class SwipeDeckController {
  _SwipeDeckState? _state;

  Future<void> next() async => _state?._goNext();
  Future<void> previous() async => _state?._goPrevious();
}

/// Tumpukan kartu yang bisa digeser: ke kiri untuk lanjut, ke kanan untuk
/// kembali. Kartu berikutnya membesar mengikuti gerakan jari.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.controller,
    required this.index,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemKey,
    required this.onIndexChanged,
    required this.onFinished,
    required this.onTap,
  });

  final SwipeDeckController controller;
  final int index;
  final int itemCount;
  final DeckCardBuilder itemBuilder;
  final Key Function(int index) itemKey;
  final ValueChanged<int> onIndexChanged;

  /// Dipanggil setelah kartu terakhir digeser keluar.
  final VoidCallback onFinished;
  final VoidCallback onTap;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  /// 0 = diam, -1 = kartu aktif sudah keluar ke kiri,
  /// 1 = kartu sebelumnya sudah masuk penuh dari kiri.
  late final AnimationController _position = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: 0,
  );

  bool _isCommitting = false;
  double _dragDistance = 0;
  double _width = 1;

  bool get _hasPrevious => widget.index > 0;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _position.dispose();
    super.dispose();
  }

  Future<void> _goNext() => _commit(-1);

  Future<void> _goPrevious() async {
    if (_hasPrevious) await _commit(1);
  }

  Future<void> _commit(double target) async {
    if (_isCommitting) return;
    _isCommitting = true;
    HapticFeedback.selectionClick();

    await _position.animateTo(
      target,
      duration: Duration(
        milliseconds: (320 * (target - _position.value).abs()).round() + 60,
      ),
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;

    if (target < 0 && widget.index == widget.itemCount - 1) {
      // Biarkan posisi tetap di luar layar; halaman berpindah ke ringkasan.
      widget.onFinished();
      return;
    }

    _position.value = 0;
    widget.onIndexChanged(widget.index + (target < 0 ? 1 : -1));
    _isCommitting = false;
  }

  void _onDragStart(DragStartDetails details) {
    if (_isCommitting) return;
    _position.stop();
    _dragDistance = _position.value * _width;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isCommitting) return;
    _dragDistance += details.delta.dx;
    var value = _dragDistance / _width;
    // Efek karet saat tidak ada kartu sebelumnya.
    if (value > 0 && !_hasPrevious) value *= 0.18;
    _position.value = value.clamp(-1.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_isCommitting) return;
    final velocity = details.primaryVelocity ?? 0;
    final value = _position.value;

    if (value < 0 && (value < -0.25 || velocity < -700)) {
      _goNext();
    } else if (value > 0 && _hasPrevious && (value > 0.25 || velocity > 700)) {
      _goPrevious();
    } else {
      _springBack();
    }
  }

  void _springBack() {
    _position.animateTo(
      0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = math.max(constraints.maxWidth, 1);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!_isCommitting) widget.onTap();
          },
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          onHorizontalDragCancel: () {
            if (!_isCommitting) _springBack();
          },
          child: AnimatedBuilder(
            animation: _position,
            builder: (context, _) => Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: _buildLayers(),
            ),
          ),
        );
      },
    );
  }

  /// Daftar lapisan dari yang paling belakang ke paling depan.
  List<Widget> _buildLayers() {
    final index = widget.index;
    final p = _position.value;
    final showingPrevious = p > 0 && _hasPrevious;
    final layers = <Widget>[];

    if (showingPrevious) {
      // Kartu aktif mundur ke belakang, kartu sebelumnya meluncur masuk.
      if (index + 1 < widget.itemCount) {
        layers.add(_layer(index + 1, depth: 1 + p));
      }
      layers.add(_layer(index, depth: p));
      layers.add(_layer(index - 1, slide: p - 1));
    } else {
      final progress = p < 0 ? -p : 0.0;
      if (index + 2 < widget.itemCount) {
        layers.add(_layer(index + 2, depth: 2 - progress));
      }
      if (index + 1 < widget.itemCount) {
        layers.add(_layer(index + 1, depth: 1 - progress));
      }
      layers.add(_layer(index, slide: p, isTop: true));
    }
    return layers;
  }

  Widget _layer(
    int index, {
    double depth = 0,
    double slide = 0,
    bool isTop = false,
  }) {
    return IgnorePointer(
      key: widget.itemKey(index),
      ignoring: !isTop,
      child: ExcludeSemantics(
        excluding: !isTop,
        child: Transform.translate(
          offset: Offset(slide * _width * 1.25, depth * 16),
          child: Transform.rotate(
            angle: slide * 0.14,
            child: Transform.scale(
              scale: 1 - depth * 0.06,
              child: widget.itemBuilder(context, index, isTop),
            ),
          ),
        ),
      ),
    );
  }
}
