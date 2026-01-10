import 'package:flame/text.dart';
import 'package:flutter/material.dart';

class GameTextPaints {
  GameTextPaints._();

  // Grid numbers in the cells
  static TextPaint cellNumber(double fontSize) => TextPaint(
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.0,
      color: Colors.black,
    ),
  );
}
