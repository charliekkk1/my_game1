import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'grid/difficulty.dart';
import 'grid/grid_generator.dart';
import 'grid/grid_model.dart';

typedef GameOverCallback = void Function(int score);

class ReversedFinderGame extends FlameGame with TapCallbacks {
  final Difficulty difficulty;
  final int initialHighScore;
  final GameOverCallback onGameOver;

  final ValueNotifier<int> remainingSeconds = ValueNotifier<int>(0);
  final ValueNotifier<int> score = ValueNotifier<int>(0);

  final GridGenerator _generator;
  GridRound? _round;

  final List<_CellComponent> _cells = [];
  double _accum = 0;

  // Grid spacing
  double _xStep = 0;
  double _yStep = 0;

  // ✅ Fixed font size based on EASY layout so it stays the same for all difficulties
  double _fixedNumberFontSize = 22;

  ReversedFinderGame({
    required this.difficulty,
    required this.initialHighScore,
    required this.onGameOver,
  }) : _generator = GridGenerator();

  @override
  Color backgroundColor() => const Color(0xFFFFFFFF);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _startNewGame();
  }

  void _startNewGame() {
    score.value = 0;
    _startNewRound();
  }

  void _startNewRound() {
    remainingSeconds.value = difficulty.seconds;

    // We'll generate after we compute the final rows/cols we can actually fit.
    _rebuildGrid();
  }

  void _rebuildGrid() {
    // Clear old cells
    for (final c in _cells) {
      c.removeFromParent();
    }
    _cells.clear();

    // Layout
    const padding = 14.0;
    final availableW = max(0.0, size.x - padding * 2);
    final availableH = max(0.0, size.y - padding * 2);

    final desiredCols = difficulty.cols;
    final desiredRows = difficulty.rows;

    // ✅ Horizontal spacing based on requested columns (this "squeezes" numbers closer)
    _xStep = availableW / desiredCols;

    // ✅ Compute fixed font size using EASY as the reference.
    // This makes the numbers the SAME SIZE for Easy/Medium/Hard.
    final easyXStep = availableW / Difficulty.easy.cols;
    _fixedNumberFontSize = _fontFromXStep(easyXStep);

    // ✅ Prevent vertical overlap by clamping rows if needed.
    // Minimum row height required to draw the font cleanly (tweakable).
    final minRowHeight = _fixedNumberFontSize * 1.35;

    final maxRowsThatFit = minRowHeight > 0 ? (availableH / minRowHeight).floor() : desiredRows;
    final rows = max(1, min(desiredRows, maxRowsThatFit));

    // ✅ Vertical spacing fills the screen with those rows
    _yStep = availableH / rows;

    // Now generate the round using the final rows & desiredCols
    _round = _generator.generate(rows: rows, cols: desiredCols);

    final round = _round!;
    final total = round.rows * round.cols;

    final gridW = _xStep * round.cols;
    final gridH = _yStep * round.rows;

    final originX = (size.x - gridW) / 2;
    final originY = (size.y - gridH) / 2;

    for (int i = 0; i < total; i++) {
      final r = i ~/ round.cols;
      final c = i % round.cols;

      final x = originX + c * _xStep;
      final y = originY + r * _yStep;

      final cell = _CellComponent(
        index: i,
        value: round.cells[i],
        fixedFontSize: _fixedNumberFontSize,
        position: Vector2(x, y),
        size: Vector2(_xStep, _yStep), // ✅ rectangular cells (xStep != yStep)
      );

      _cells.add(cell);
      add(cell);
    }
  }

  double _fontFromXStep(double xStep) {
    // Original feel: based on cell width
    final v = xStep * 0.38;
    if (v < 14) return 14;
    if (v > 34) return 34;
    return v;
  }

  @override
  void update(double dt) {
    super.update(dt);

    _accum += dt;
    if (_accum >= 1.0) {
      _accum -= 1.0;
      final v = remainingSeconds.value - 1;
      remainingSeconds.value = v;

      if (v <= 0) {
        _triggerGameOver();
      }
    }
  }

  void _triggerGameOver() {
    pauseEngine();
    onGameOver(score.value);
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);

    if (paused) return;
    final round = _round;
    if (round == null) return;

    final p = event.canvasPosition;

    for (final cell in _cells) {
      if (cell.containsPoint(p)) {
        final isCorrect = cell.index == round.targetIndex;
        if (isCorrect) {
          cell.flashCorrect();
          score.value += 1;

          Future.delayed(const Duration(milliseconds: 140), () {
            if (paused) return;
            _startNewRound();
          });
        } else {
          cell.flashWrong();
        }
        return;
      }
    }
  }
}

class _CellComponent extends PositionComponent {
  final int index;
  final String value;
  final double fixedFontSize;

  late final TextComponent _text;

  double _flashTime = 0;
  ui.Paint? _flashPaint;

  _CellComponent({
    required this.index,
    required this.value,
    required this.fixedFontSize,
    required super.position,
    required super.size,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _text = TextComponent(
      text: value,
      position: size / 2,
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: fixedFontSize,
          fontWeight: FontWeight.w600, // ✅ thinner
          letterSpacing: 0.8,          // ✅ less heavy look
          color: Colors.black,
        ),
      ),
    );

    add(_text);
  }

  bool containsPoint(Vector2 p) {
    return p.x >= position.x &&
        p.x <= position.x + size.x &&
        p.y >= position.y &&
        p.y <= position.y + size.y;
  }

  void flashCorrect() {
    _flashPaint = ui.Paint()..color = const Color(0xFF6CEA45);
    _flashTime = 0.18;
  }

  void flashWrong() {
    _flashPaint = ui.Paint()..color = const Color(0xFFFF6B6B);
    _flashTime = 0.14;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_flashTime > 0) {
      _flashTime -= dt;
      if (_flashTime <= 0) {
        _flashTime = 0;
        _flashPaint = null;
      }
    }
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);

    if (_flashPaint != null) {
      final rect = ui.Rect.fromLTWH(0, 0, size.x, size.y);
      canvas.drawRect(rect, _flashPaint!);
    }
  }
}
