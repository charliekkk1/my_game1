import 'dart:math';
import 'grid_model.dart';

class GridGenerator {
  final Random _rng;
  GridGenerator({Random? rng}) : _rng = rng ?? Random();

  GridRound generate({required int rows, required int cols}) {
    final total = rows * cols;

    // Pick base number: 2-digit, not multiple of 10, not palindrome (11,22,...)
    int base;
    while (true) {
      base = 10 + _rng.nextInt(90); // 10..99
      if (base % 10 == 0) continue; // exclude 10,20,30,...
      final tens = base ~/ 10;
      final ones = base % 10;
      if (tens == ones) continue; // exclude 11,22,... (reverse would be same)
      break;
    }

    final reversed = _reverse2Digits(base);

    // Choose where the reversed one is
    final targetIndex = _rng.nextInt(total);

    final baseStr = base.toString().padLeft(2, '0');
    final revStr = reversed.toString().padLeft(2, '0');

    final cells = List<String>.generate(
      total,
          (i) => i == targetIndex ? revStr : baseStr,
    );

    return GridRound(
      rows: rows,
      cols: cols,
      baseNumber: base,
      reversedNumber: reversed,
      targetIndex: targetIndex,
      cells: cells,
    );
  }

  int _reverse2Digits(int n) {
    final tens = n ~/ 10;
    final ones = n % 10;
    return ones * 10 + tens;
  }
}
