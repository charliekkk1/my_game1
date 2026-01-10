import 'dart:async';
import 'package:flutter/material.dart';
import 'difficulty_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ✅ Off-white tinted background (not pure white)
  static const Color _bg = Color(0xFFF3F5F8);

  // Accent (same as your old buttons)
  static const Color _gold = Color(0xFFFFC15A);

  // Title color: slightly darker than white (very subtle on white card)
  static const Color _titleSoft = Color(0xFFE9EDF2);

  final List<_DemoPattern> _patterns = const [
    _DemoPattern(base: 32, reversed: 23, targetIndex: 4),
    _DemoPattern(base: 75, reversed: 57, targetIndex: 6),
    _DemoPattern(base: 49, reversed: 94, targetIndex: 5),
    _DemoPattern(base: 28, reversed: 82, targetIndex: 3),
    _DemoPattern(base: 73, reversed: 37, targetIndex: 7),
  ];

  int _patternIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        _patternIndex = (_patternIndex + 1) % _patterns.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    // Same proportions as before
    final double topCardHeight = media.size.height * 0.30;
    const double topRadius = 26;

    // Demo card placement (unchanged)
    const double demoCardWidth = 170;
    const double demoCardApproxHeight = 110;

    final double topCardBottom = topCardHeight;
    final double demoTop = topCardBottom - (demoCardApproxHeight / 2);

    // Cards block placement (middle)
    final double cardsTop = demoTop + 150;

    final pattern = _patterns[_patternIndex];

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned.fill(child: Container(color: _bg)),

          // TOP WHITE CARD
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: topCardHeight,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(topRadius),
                  bottomRight: Radius.circular(topRadius),
                  topLeft: Radius.circular(topRadius),
                  topRight: Radius.circular(topRadius),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: media.padding.top + 26),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Яeversed',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: _titleSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'number finder',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                        color: Colors.black.withOpacity(0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // DEMO CARD (hanging)
          Positioned(
            left: 0,
            right: 0,
            top: demoTop,
            child: Center(
              child: SizedBox(
                width: demoCardWidth,
                child: _DemoCard(pattern: pattern),
              ),
            ),
          ),

          // ✅ MODE CARDS (middle, modern indented/raised look on off-white background)
          Positioned(
            left: 0,
            right: 0,
            top: cardsTop,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      title: 'Multiplayer',
                      subtitle: 'Coming soon',
                      enabled: false,
                      onTap: () {},
                      accent: _gold,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ModeCard(
                      title: 'Solo',
                      subtitle: 'Play now',
                      enabled: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DifficultyScreen(),
                          ),
                        );
                      },
                      accent: _gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== MODE CARD =====================

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;
  final Color accent;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              // Light highlight (top-left) to feel "lifted" on off-white bg
              BoxShadow(
                color: Color(0xCCFFFFFF),
                blurRadius: 16,
                offset: Offset(-6, -6),
              ),
              // Soft dark shadow (bottom-right)
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 18,
                offset: Offset(8, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Accent pill (keeps your orange button identity)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: Colors.black.withOpacity(0.70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== DEMO CARD =====================

class _DemoCard extends StatelessWidget {
  final _DemoPattern pattern;
  const _DemoCard({required this.pattern});

  @override
  Widget build(BuildContext context) {
    final baseStr = pattern.base.toString().padLeft(2, '0');
    final revStr = pattern.reversed.toString().padLeft(2, '0');

    final cells = List<String>.generate(
      9,
          (i) => i == pattern.targetIndex ? revStr : baseStr,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: _Mini3x3(cells: cells, targetIndex: pattern.targetIndex),
    );
  }
}

class _Mini3x3 extends StatelessWidget {
  final List<String> cells;
  final int targetIndex;

  const _Mini3x3({
    required this.cells,
    required this.targetIndex,
  });

  static const double _cell = 26;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    Widget cell(int i) {
      final isTarget = i == targetIndex;
      return Container(
        width: _cell,
        height: _cell,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isTarget ? const Color(0xFF6BD968) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          cells[i],
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: isTarget ? Colors.white : Colors.black.withOpacity(0.80),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            cell(0),
            const SizedBox(width: _gap),
            cell(1),
            const SizedBox(width: _gap),
            cell(2),
          ],
        ),
        const SizedBox(height: _gap),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            cell(3),
            const SizedBox(width: _gap),
            cell(4),
            const SizedBox(width: _gap),
            cell(5),
          ],
        ),
        const SizedBox(height: _gap),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            cell(6),
            const SizedBox(width: _gap),
            cell(7),
            const SizedBox(width: _gap),
            cell(8),
          ],
        ),
      ],
    );
  }
}

// ===================== MODEL =====================

class _DemoPattern {
  final int base;
  final int reversed;
  final int targetIndex;

  const _DemoPattern({
    required this.base,
    required this.reversed,
    required this.targetIndex,
  });
}
