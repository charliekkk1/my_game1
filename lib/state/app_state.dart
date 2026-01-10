import 'package:flutter/foundation.dart';

import '../game/grid/difficulty.dart';
import 'highscore_repo.dart';

class AppState extends ChangeNotifier {
  final HighScoreRepo _repo = HighScoreRepo();

  Difficulty? selectedDifficulty;

  final Map<Difficulty, int> _highScores = {
    Difficulty.easy: 0,
    Difficulty.medium: 0,
    Difficulty.hard: 0,
  };

  Future<void> init() async {
    // load highscores
    for (final d in Difficulty.values) {
      _highScores[d] = await _repo.getHighScore(d);
    }
    notifyListeners();
  }

  void selectDifficulty(Difficulty d) {
    selectedDifficulty = d;
    notifyListeners();
  }

  int highScore(Difficulty d) => _highScores[d] ?? 0;

  Future<void> maybeUpdateHighScore(Difficulty d, int score) async {
    final current = highScore(d);
    if (score > current) {
      _highScores[d] = score;
      notifyListeners();
      await _repo.setHighScore(d, score);
    }
  }
}
