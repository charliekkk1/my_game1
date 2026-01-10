class GridRound {
  final int rows;
  final int cols;

  final int baseNumber;
  final int reversedNumber;

  /// index in [0..rows*cols-1] containing the reversedNumber
  final int targetIndex;

  /// length = rows*cols, each element is a 2-digit string
  final List<String> cells;

  GridRound({
    required this.rows,
    required this.cols,
    required this.baseNumber,
    required this.reversedNumber,
    required this.targetIndex,
    required this.cells,
  });
}
