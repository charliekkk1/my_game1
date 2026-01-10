import 'package:shared_preferences/shared_preferences.dart';
import '../game/grid/difficulty.dart';

class HighScoreRepo {
  static String _key(Difficulty d) => 'highscore_${d.name}';

  Future<int> getHighScore(Difficulty d) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key(d)) ?? 0;
  }

  Future<void> setHighScore(Difficulty d, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(d), value);
  }
}
