import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/grid/difficulty.dart';
import '../game/reversed_finder_game.dart';
import '../state/app_state.dart';
import 'home_screen.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late ReversedFinderGame _game;

  @override
  void initState() {
    super.initState();
    _game = _createGame();
  }

  ReversedFinderGame _createGame() {
    final appState = context.read<AppState>();
    return ReversedFinderGame(
      difficulty: widget.difficulty,
      initialHighScore: appState.highScore(widget.difficulty),
      onGameOver: (score) async {
        await appState.maybeUpdateHighScore(widget.difficulty, score);
        if (mounted) {
          _game.overlays.add(GameOverOverlay.id);
        }
      },
    );
  }

  void _restart() {
    setState(() {
      _game = _createGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final hs = appState.highScore(widget.difficulty);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ───────────── TOP HUD ─────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.home),
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                            (_) => false,
                      );
                    },
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.difficulty.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<int>(
                    valueListenable: _game.remainingSeconds,
                    builder: (_, v, __) => Text(
                      '$v',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<int>(
                    valueListenable: _game.score,
                    builder: (_, v, __) => Row(
                      children: [
                        const Text(
                          'score:',
                          style: TextStyle(fontSize: 14, letterSpacing: 0.6),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$v',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_outlined, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '$hs',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ───────────── SUBTLE SHADOW SEPARATOR ─────────────
            Container(
              height: 1,
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000), // very subtle
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),

            // ───────────── GAME AREA ─────────────
            Expanded(
              child: GameWidget<ReversedFinderGame>(
                game: _game,
                overlayBuilderMap: {
                  GameOverOverlay.id: (ctx, game) {
                    return GameOverOverlay(
                      score: game.score.value,
                      onRestart: () {
                        game.overlays.remove(GameOverOverlay.id);
                        _restart();
                      },
                      onHome: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                              (_) => false,
                        );
                      },
                    );
                  },
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  static const id = 'game_over';

  final int score;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const GameOverOverlay({
    super.key,
    required this.score,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                blurRadius: 24,
                offset: Offset(0, 12),
                color: Color(0x33000000),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Game over',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your score is\n$score',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, letterSpacing: 0.6),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FilledButton(
                    onPressed: onRestart,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF8FD3FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text('Restart'),
                  ),
                  FilledButton(
                    onPressed: onHome,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text('Home'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
