import 'package:flutter/material.dart';

enum Difficulty {
  easy,
  medium,
  hard;

  // ✅ All levels use 15 seconds
  int get seconds => 15;

  // ✅ Fixed grid sizes per difficulty
  int get cols => switch (this) {
    Difficulty.easy => 6,    // 6 wide
    Difficulty.medium => 9,  // 9 wide
    Difficulty.hard => 11,    // 9 wide
  };

  int get rows => switch (this) {
    Difficulty.easy => 11,    // 11 high
    Difficulty.medium => 11,  // 11 high
    Difficulty.hard => 18,    // 13 high
  };

  String get label => switch (this) {
    Difficulty.easy => 'Easy',
    Difficulty.medium => 'Medium',
    Difficulty.hard => 'Hard',
  };

  Color get dotColor => switch (this) {
    Difficulty.easy => const Color(0xFF6BD968),
    Difficulty.medium => const Color(0xFFFFC247),
    Difficulty.hard => const Color(0xFFFF4B4B),
  };
}
