import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/grid/difficulty.dart';
import '../state/app_state.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  late final PageController _pageController;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.72);

    // Auto-select Easy
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().selectDifficulty(Difficulty.easy);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Difficulty _difficultyFromIndex(int i) {
    return switch (i) {
      0 => Difficulty.easy,
      1 => Difficulty.medium,
      _ => Difficulty.hard,
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final selected = appState.selectedDifficulty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Text(
              'Pick a difficulty',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),

            const Spacer(flex: 2),

            // ✅ Carousel area with extra space so shadows don't get clipped
            SizedBox(
              height: 300, // was 260
              child: Padding(
                padding: const EdgeInsets.only(bottom: 26), // space for shadow fade
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 3,
                  onPageChanged: (i) {
                    setState(() => _pageIndex = i);
                    context.read<AppState>().selectDifficulty(_difficultyFromIndex(i));
                  },
                  itemBuilder: (context, i) {
                    final d = _difficultyFromIndex(i);
                    final isActive = i == _pageIndex;

                    return Center(
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 180),
                        scale: isActive ? 1.0 : 0.94,
                        child: _DifficultyCard(difficulty: d, isActive: isActive),
                      ),
                    );
                  },
                ),
              ),
            ),

            const Spacer(flex: 2),

            // Start button
            SizedBox(
              width: 160,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: selected == null
                      ? Colors.grey.shade400
                      : const Color(0xFF8FD3FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                onPressed: selected == null
                    ? null
                    : () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameScreen(difficulty: selected),
                    ),
                  );
                },
                child: const Text('Start', style: TextStyle(letterSpacing: 0.8)),
              ),
            ),

            const SizedBox(height: 18),

            // Highscores title
            const Text(
              'Your highscore',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _HighScoreCard(
                  difficulty: Difficulty.easy,
                  value: appState.highScore(Difficulty.easy),
                ),
                _HighScoreCard(
                  difficulty: Difficulty.medium,
                  value: appState.highScore(Difficulty.medium),
                ),
                _HighScoreCard(
                  difficulty: Difficulty.hard,
                  value: appState.highScore(Difficulty.hard),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  final Difficulty difficulty;
  final bool isActive;

  const _DifficultyCard({
    required this.difficulty,
    required this.isActive,
  });

  int get _litStars => switch (difficulty) {
    Difficulty.easy => 1,
    Difficulty.medium => 2,
    Difficulty.hard => 3,
  };

  Color get _litColor => switch (difficulty) {
    Difficulty.easy => const Color(0xFF6BD968),
    Difficulty.medium => const Color(0xFFFFC247),
    Difficulty.hard => const Color(0xFFFF4B4B),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isActive ? 0.10 : 0.06),
            blurRadius: isActive ? 18 : 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              difficulty.label,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Star(isLit: _litStars >= 1, litColor: _litColor, size: 52),
                const SizedBox(width: 14),
                _Star(isLit: _litStars >= 2, litColor: _litColor, size: 52),
              ],
            ),
            const SizedBox(height: 10),
            _Star(isLit: _litStars >= 3, litColor: _litColor, size: 52),
          ],
        ),
      ),
    );
  }
}

class _HighScoreCard extends StatelessWidget {
  final Difficulty difficulty;
  final int value;

  const _HighScoreCard({
    required this.difficulty,
    required this.value,
  });

  int get _litStars => switch (difficulty) {
    Difficulty.easy => 1,
    Difficulty.medium => 2,
    Difficulty.hard => 3,
  };

  Color get _litColor => switch (difficulty) {
    Difficulty.easy => const Color(0xFF6BD968),
    Difficulty.medium => const Color(0xFFFFC247),
    Difficulty.hard => const Color(0xFFFF4B4B),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Star(isLit: _litStars >= 1, litColor: _litColor, size: 16),
              const SizedBox(width: 4),
              _Star(isLit: _litStars >= 2, litColor: _litColor, size: 16),
              const SizedBox(width: 4),
              _Star(isLit: _litStars >= 3, litColor: _litColor, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _Star extends StatelessWidget {
  final bool isLit;
  final Color litColor;
  final double size;

  const _Star({
    required this.isLit,
    required this.litColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.star_rounded,
      size: size,
      color: isLit ? litColor : const Color(0xFFBDBDBD),
    );
  }
}
