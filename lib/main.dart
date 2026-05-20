import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const NeonMatchApp());
}

// ─── App Root ────────────────────────────────────────────────────────────────

class NeonMatchApp extends StatelessWidget {
  const NeonMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neon Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'monospace',
        scaffoldBackgroundColor: const Color(0xFF06070D),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MenuScreen(),
    );
  }
}

// ─── Palette ──────────────────────────────────────────────────────────────────

class Neon {
  static const bg = Color(0xFF06070D);
  static const panel = Color(0xFF0E1020);
  static const cyan = Color(0xFF00E5FF);
  static const magenta = Color(0xFFFF2D95);
  static const lime = Color(0xFFB6FF00);
  static const amber = Color(0xFFFFB300);
  static const violet = Color(0xFF9D4EDD);
}

// ─── Difficulty Config ────────────────────────────────────────────────────────
// DIFFERENT from Exercise-2: difficulty is not just grid size. Each tier layers
// on a distinct *mechanic* (peek time, optional move limit, optional countdown
// timer, and number of strikes/lives allowed before game over).

enum Difficulty { chill, blitz, gauntlet }

class DifficultyConfig {
  final String label;
  final String tagline;
  final IconData icon;
  final int cols;
  final int rows;
  final Color color;
  final int peekSeconds; // how long all cards are revealed at start
  final int? countdownSeconds; // null = no countdown, else lose when it hits 0
  final int strikes; // mismatches allowed before game over (0 = unlimited)
  final int basePointsPerPair;

  const DifficultyConfig({
    required this.label,
    required this.tagline,
    required this.icon,
    required this.cols,
    required this.rows,
    required this.color,
    required this.peekSeconds,
    required this.countdownSeconds,
    required this.strikes,
    required this.basePointsPerPair,
  });

  int get totalCards => cols * rows;
  int get pairs => totalCards ~/ 2;
}

const Map<Difficulty, DifficultyConfig> kDifficultyMap = {
  Difficulty.chill: DifficultyConfig(
    label: 'CHILL',
    tagline: 'No timer · 3s peek · unlimited strikes',
    icon: Icons.spa_outlined,
    cols: 4,
    rows: 4,
    color: Neon.lime,
    peekSeconds: 3,
    countdownSeconds: null,
    strikes: 0,
    basePointsPerPair: 100,
  ),
  Difficulty.blitz: DifficultyConfig(
    label: 'BLITZ',
    tagline: '90s countdown · 2s peek · 5 strikes',
    icon: Icons.bolt_outlined,
    cols: 5,
    rows: 4,
    color: Neon.cyan,
    peekSeconds: 2,
    countdownSeconds: 90,
    strikes: 5,
    basePointsPerPair: 150,
  ),
  Difficulty.gauntlet: DifficultyConfig(
    label: 'GAUNTLET',
    tagline: '75s countdown · 1s peek · 3 strikes',
    icon: Icons.local_fire_department_outlined,
    cols: 6,
    rows: 6,
    color: Neon.magenta,
    peekSeconds: 1,
    countdownSeconds: 75,
    strikes: 3,
    basePointsPerPair: 200,
  ),
};

// ─── Symbol Set ───────────────────────────────────────────────────────────────
// DIFFERENT from Exercise-2 (which used emoji): we use Material icons + a neon
// color so each face is a glowing glyph, fitting the arcade aesthetic.

class Sym {
  final IconData icon;
  final Color color;
  const Sym(this.icon, this.color);
}

const List<Sym> kAllSymbols = [
  Sym(Icons.favorite, Neon.magenta),
  Sym(Icons.star, Neon.amber),
  Sym(Icons.bolt, Neon.cyan),
  Sym(Icons.ac_unit, Color(0xFF7FE7FF)),
  Sym(Icons.brightness_7, Neon.amber),
  Sym(Icons.nightlight_round, Neon.violet),
  Sym(Icons.diamond, Neon.cyan),
  Sym(Icons.spa, Neon.lime),
  Sym(Icons.music_note, Neon.magenta),
  Sym(Icons.rocket_launch, Neon.amber),
  Sym(Icons.anchor, Neon.cyan),
  Sym(Icons.pets, Neon.lime),
  Sym(Icons.local_florist, Neon.magenta),
  Sym(Icons.cyclone, Neon.violet),
  Sym(Icons.water_drop, Color(0xFF7FE7FF)),
  Sym(Icons.eco, Neon.lime),
  Sym(Icons.whatshot, Neon.amber),
  Sym(Icons.psychology, Neon.violet),
  Sym(Icons.casino, Neon.magenta),
  Sym(Icons.flare, Neon.cyan),
  Sym(Icons.hexagon, Neon.lime),
  Sym(Icons.token, Neon.amber),
  Sym(Icons.bug_report, Neon.lime),
  Sym(Icons.shield_moon, Neon.violet),
];

// ─── Card Model ───────────────────────────────────────────────────────────────

class CardModel {
  final int id;
  final int symbolIndex;
  bool isFaceUp;
  bool isMatched;

  CardModel({
    required this.id,
    required this.symbolIndex,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}

// ─── Menu Screen ─────────────────────────────────────────────────────────────

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.2,
            colors: [Color(0xFF161A36), Neon.bg],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Glowing title
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) {
                      final glow = 12 + _pulse.value * 18;
                      return Column(
                        children: [
                          Icon(
                            Icons.grid_view_rounded,
                            size: 64,
                            color: Neon.cyan,
                            shadows: [
                              Shadow(color: Neon.cyan, blurRadius: glow),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'NEON MATCH',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 8,
                              shadows: [
                                Shadow(color: Neon.magenta, blurRadius: glow),
                                Shadow(color: Neon.cyan, blurRadius: glow * 0.6),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '// MEMORY GRID PROTOCOL',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.45),
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 44),
                  Text(
                    'CHOOSE YOUR MODE',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                      letterSpacing: 5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final entry in kDifficultyMap.entries)
                    _ModeCard(
                      config: entry.value,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GameScreen(
                            difficulty: entry.key,
                            config: entry.value,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _HowToPlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatefulWidget {
  final DifficultyConfig config;
  final VoidCallback onTap;

  const _ModeCard({required this.config, required this.onTap});

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.config.color;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          width: 320,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          decoration: BoxDecoration(
            color: Neon.panel,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.withOpacity(0.8), width: 1.5),
            boxShadow: [
              BoxShadow(color: c.withOpacity(0.35), blurRadius: 16, spreadRadius: -2),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.config.icon, color: c, size: 30,
                  shadows: [Shadow(color: c, blurRadius: 12)]),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.config.label,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.config.cols}×${widget.config.rows}',
                          style: TextStyle(
                            color: c,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.config.tagline,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.withOpacity(0.8)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowToPlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SCORING',
              style: TextStyle(
                  color: Neon.amber,
                  fontSize: 11,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'Match pairs to score. Chain matches with no '
            'mismatch in between to build a COMBO multiplier '
            '(×2, ×3 …). Mismatches cost points and reset the '
            'combo. Beat the clock for a time bonus.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Game Screen ──────────────────────────────────────────────────────────────

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final DifficultyConfig config;

  const GameScreen({super.key, required this.difficulty, required this.config});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

enum GamePhase { peeking, playing, won, lost }

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late List<CardModel> _cards;
  final List<int> _flipped = [];
  bool _locked = false;

  // Scoring state (DIFFERENT: numeric points + combo, not star rating)
  int _score = 0;
  int _combo = 0; // consecutive matches
  int _bestCombo = 0;
  int _matches = 0;
  int _strikesUsed = 0;

  GamePhase _phase = GamePhase.peeking;

  // Timing
  Timer? _ticker;
  int _elapsed = 0; // seconds elapsed
  int _remaining = 0; // seconds left (countdown modes)
  int _peekLeft = 0;

  // floating score popups
  final List<_FloatingText> _popups = [];

  late AnimationController _overlayCtl;
  late Animation<double> _overlayScale;
  late AnimationController _comboCtl;

  @override
  void initState() {
    super.initState();
    _overlayCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _overlayScale =
        CurvedAnimation(parent: _overlayCtl, curve: Curves.elasticOut);
    _comboCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _initGame();
  }

  void _initGame() {
    final random = Random();
    final chosen = List<int>.generate(kAllSymbols.length, (i) => i)
      ..shuffle(random);
    final picked = chosen.take(widget.config.pairs).toList();
    final doubled = [...picked, ...picked]..shuffle(random);

    _cards = List.generate(
      doubled.length,
      (i) => CardModel(id: i, symbolIndex: doubled[i], isFaceUp: true),
    );

    _flipped.clear();
    _locked = true; // locked during peek
    _score = 0;
    _combo = 0;
    _bestCombo = 0;
    _matches = 0;
    _strikesUsed = 0;
    _elapsed = 0;
    _popups.clear();
    _remaining = widget.config.countdownSeconds ?? 0;
    _peekLeft = widget.config.peekSeconds;
    _phase = GamePhase.peeking;

    _ticker?.cancel();
    _startPeekCountdown();
  }

  void _startPeekCountdown() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _peekLeft--;
        if (_peekLeft <= 0) {
          _endPeek();
        }
      });
    });
  }

  void _endPeek() {
    _ticker?.cancel();
    for (final c in _cards) {
      c.isFaceUp = false;
    }
    _phase = GamePhase.playing;
    _locked = false;
    _startMainTicker();
  }

  void _startMainTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed++;
        if (widget.config.countdownSeconds != null) {
          _remaining--;
          if (_remaining < 0) _remaining = 0;
        }
      });
      // Handle the lose transition outside the tick's setState to avoid
      // a nested setState call.
      if (widget.config.countdownSeconds != null && _remaining <= 0) {
        _loseGame();
      }
    });
  }

  void _onCardTap(int index) {
    if (_phase != GamePhase.playing) return;
    if (_locked) return;
    if (_cards[index].isMatched) return;
    if (_cards[index].isFaceUp) return;

    setState(() {
      _cards[index].isFaceUp = true;
      _flipped.add(index);
    });

    if (_flipped.length == 2) {
      _locked = true;
      _checkMatch();
    }
  }

  void _checkMatch() {
    final a = _flipped[0];
    final b = _flipped[1];
    final isMatch = _cards[a].symbolIndex == _cards[b].symbolIndex;

    if (isMatch) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() {
          _cards[a].isMatched = true;
          _cards[b].isMatched = true;
          _flipped.clear();
          _locked = false;
          _matches++;
          _combo++;
          _bestCombo = max(_bestCombo, _combo);

          // Scoring: base × combo multiplier
          final gained = widget.config.basePointsPerPair * _combo;
          _score += gained;

          // floating popup near the matched card
          _spawnPopup('+$gained', Neon.lime);
          if (_combo >= 2) {
            _comboCtl.forward(from: 0);
          }
        });

        if (_matches == widget.config.pairs) {
          _winGame();
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 750), () {
        if (!mounted) return;
        setState(() {
          _cards[a].isFaceUp = false;
          _cards[b].isFaceUp = false;
          _flipped.clear();
          _locked = false;

          // Mismatch penalty + combo reset (DIFFERENT mechanic)
          _combo = 0;
          const penalty = 25;
          _score = max(0, _score - penalty);
          _spawnPopup('-$penalty', Neon.magenta);

          _strikesUsed++;
        });

        if (widget.config.strikes > 0 &&
            _strikesUsed >= widget.config.strikes) {
          _loseGame();
        }
      });
    }
  }

  void _spawnPopup(String text, Color color) {
    final popup = _FloatingText(text, color);
    _popups.add(popup);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _popups.remove(popup));
    });
  }

  int get _timeBonus {
    if (widget.config.countdownSeconds == null) {
      // Faster finish = bigger bonus in chill mode
      return max(0, 600 - _elapsed * 5);
    }
    return _remaining * 10; // leftover seconds in timed modes
  }

  void _winGame() {
    _ticker?.cancel();
    setState(() {
      _score += _timeBonus;
      _phase = GamePhase.won;
    });
    _overlayCtl.forward(from: 0);
  }

  void _loseGame() {
    _ticker?.cancel();
    setState(() {
      _phase = GamePhase.lost;
      _locked = true;
    });
    _overlayCtl.forward(from: 0);
  }

  void _restartGame() {
    _overlayCtl.reset();
    setState(_initGame);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _overlayCtl.dispose();
    _comboCtl.dispose();
    super.dispose();
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.config.color;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF12162E), Neon.bg],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildTopBar(context, c),
                  _buildHud(c),
                  Expanded(child: _buildGrid()),
                  _buildBottomBar(),
                ],
              ),
              if (_phase == GamePhase.peeking) _buildPeekBanner(c),
              for (final p in _popups)
                Positioned.fill(child: IgnorePointer(child: p)),
              if (_phase == GamePhase.won || _phase == GamePhase.lost)
                _buildOverlay(c),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Icon(widget.config.icon, color: c, size: 20,
              shadows: [Shadow(color: c, blurRadius: 10)]),
          const SizedBox(width: 8),
          Text(
            widget.config.label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              shadows: [Shadow(color: c, blurRadius: 10)],
            ),
          ),
          const Spacer(),
          // Strikes indicator (DIFFERENT mechanic)
          if (widget.config.strikes > 0)
            Row(
              children: List.generate(widget.config.strikes, (i) {
                final used = i < _strikesUsed;
                return Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: Icon(
                    used ? Icons.heart_broken : Icons.favorite,
                    size: 16,
                    color: used ? Colors.white24 : Neon.magenta,
                    shadows: used
                        ? null
                        : [const Shadow(color: Neon.magenta, blurRadius: 8)],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildHud(Color c) {
    final isCountdown = widget.config.countdownSeconds != null;
    final timeValue = isCountdown ? _fmt(_remaining) : _fmt(_elapsed);
    final timeLow = isCountdown && _remaining <= 10;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Neon.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _hudItem('SCORE', '$_score', Neon.lime),
          _ComboBadge(combo: _combo, ctl: _comboCtl),
          _hudItem(isCountdown ? 'TIME LEFT' : 'TIME', timeValue,
              timeLow ? Neon.magenta : Neon.cyan),
          _hudItem('PAIRS', '$_matches/${widget.config.pairs}', Neon.amber),
        ],
      ),
    );
  }

  Widget _hudItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(color: color, blurRadius: 8)],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = widget.config.cols;
          final rows = widget.config.rows;
          const spacing = 7.0;
          final cardW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
          final cardH = (constraints.maxHeight - spacing * (rows - 1)) / rows;
          final cardSize = min(cardW, cardH);

          return Center(
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children: List.generate(_cards.length, (i) {
                return SizedBox(
                  width: cardSize,
                  height: cardSize,
                  child: _MemoryCard(
                    card: _cards[i],
                    size: cardSize,
                    onTap: () => _onCardTap(i),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: GestureDetector(
        onTap: _restartGame,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Neon.violet, width: 1.5),
            boxShadow: [
              BoxShadow(color: Neon.violet.withOpacity(0.4), blurRadius: 12),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.restart_alt, color: Neon.violet, size: 20),
              const SizedBox(width: 8),
              Text(
                'RESET GRID',
                style: TextStyle(
                  color: Neon.violet,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 3,
                  shadows: [Shadow(color: Neon.violet.withOpacity(0.7), blurRadius: 8)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeekBanner(Color c) {
    return Positioned(
      top: 110,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: Neon.panel,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: c, width: 1.5),
            boxShadow: [BoxShadow(color: c.withOpacity(0.5), blurRadius: 18)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.visibility, color: c, size: 18),
              const SizedBox(width: 10),
              Text(
                'MEMORIZE… $_peekLeft',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 2,
                  shadows: [Shadow(color: c, blurRadius: 10)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(Color c) {
    final won = _phase == GamePhase.won;
    final accent = won ? Neon.lime : Neon.magenta;
    return Container(
      color: Colors.black.withOpacity(0.78),
      child: Center(
        child: ScaleTransition(
          scale: _overlayScale,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 36),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Neon.panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: accent, width: 2),
              boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 30)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  won ? Icons.emoji_events : Icons.error_outline,
                  size: 60,
                  color: accent,
                  shadows: [Shadow(color: accent, blurRadius: 20)],
                ),
                const SizedBox(height: 10),
                Text(
                  won ? 'GRID CLEARED' : 'GAME OVER',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4,
                    shadows: [Shadow(color: accent, blurRadius: 14)],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  won
                      ? _rankFor(_score)
                      : (widget.config.countdownSeconds != null &&
                              _remaining <= 0
                          ? 'Out of time!'
                          : 'Too many strikes!'),
                  style: TextStyle(
                    fontSize: 14,
                    color: accent,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 18),
                _scoreRow('Final Score', '$_score', Neon.lime),
                _scoreRow('Best Combo', '×$_bestCombo', Neon.cyan),
                _scoreRow('Pairs Found', '$_matches/${widget.config.pairs}',
                    Neon.amber),
                if (won)
                  _scoreRow('Time Bonus', '+$_timeBonus', Neon.violet),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _OverlayButton(
                        icon: Icons.replay,
                        label: 'RETRY',
                        color: Neon.lime,
                        onTap: _restartGame,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OverlayButton(
                        icon: Icons.home,
                        label: 'MENU',
                        color: Neon.cyan,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _rankFor(int score) {
    final ceiling = widget.config.pairs *
        widget.config.basePointsPerPair *
        2; // rough strong-play target
    final ratio = score / ceiling;
    if (ratio >= 0.85) return 'S-RANK · FLAWLESS MEMORY';
    if (ratio >= 0.6) return 'A-RANK · SHARP';
    if (ratio >= 0.4) return 'B-RANK · SOLID';
    return 'C-RANK · CLEARED';
  }

  Widget _scoreRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.55), fontSize: 14)),
          Text(value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 15,
                shadows: [Shadow(color: color.withOpacity(0.6), blurRadius: 6)],
              )),
        ],
      ),
    );
  }
}

// ─── Combo Badge ────────────────────────────────────────────────────────────

class _ComboBadge extends StatelessWidget {
  final int combo;
  final AnimationController ctl;
  const _ComboBadge({required this.combo, required this.ctl});

  @override
  Widget build(BuildContext context) {
    final active = combo >= 2;
    return AnimatedBuilder(
      animation: ctl,
      builder: (context, _) {
        final scale = active ? 1.0 + ctl.value * 0.35 : 1.0;
        return Transform.scale(
          scale: scale,
          child: Column(
            children: [
              Text(
                active ? '×$combo' : '—',
                style: TextStyle(
                  color: active ? Neon.magenta : Colors.white24,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  shadows: active
                      ? [const Shadow(color: Neon.magenta, blurRadius: 12)]
                      : null,
                ),
              ),
              const SizedBox(height: 2),
              Text('COMBO',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        );
      },
    );
  }
}

// ─── Floating Score Popup ─────────────────────────────────────────────────────

class _FloatingText extends StatefulWidget {
  final String text;
  final Color color;
  const _FloatingText(this.text, this.color);

  @override
  State<_FloatingText> createState() => _FloatingTextState();
}

class _FloatingTextState extends State<_FloatingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) {
          return Opacity(
            opacity: (1 - _ctl.value).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -60 * _ctl.value),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: widget.color,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: widget.color, blurRadius: 16)],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Memory Card Widget ───────────────────────────────────────────────────────

class _MemoryCard extends StatefulWidget {
  final CardModel card;
  final double size;
  final VoidCallback onTap;

  const _MemoryCard({
    required this.card,
    required this.size,
    required this.onTap,
  });

  @override
  State<_MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<_MemoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnim;
  bool _showFront = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _showFront = widget.card.isFaceUp || widget.card.isMatched;
    if (_showFront) _flipController.value = 1.0;
  }

  @override
  void didUpdateWidget(_MemoryCard old) {
    super.didUpdateWidget(old);
    final shouldShow = widget.card.isFaceUp || widget.card.isMatched;
    if (shouldShow != _showFront) {
      _showFront = shouldShow;
      if (_showFront) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Sym get _sym => kAllSymbols[widget.card.symbolIndex];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.card.isMatched ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _flipAnim,
        builder: (context, child) {
          final isShowingFront = _flipAnim.value >= 0.5;
          final angle = isShowingFront
              ? (_flipAnim.value - 1) * pi
              : _flipAnim.value * pi;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: isShowingFront ? _buildFront() : _buildBack(),
          );
        },
      ),
    );
  }

  Widget _buildBack() {
    final r = widget.size * 0.16;
    return Container(
      decoration: BoxDecoration(
        color: Neon.panel,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: Neon.cyan.withOpacity(0.5), width: 1.4),
        boxShadow: [
          BoxShadow(color: Neon.cyan.withOpacity(0.25), blurRadius: 8, spreadRadius: -2),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.blur_on,
          size: widget.size * 0.42,
          color: Neon.cyan.withOpacity(0.7),
          shadows: const [Shadow(color: Neon.cyan, blurRadius: 10)],
        ),
      ),
    );
  }

  Widget _buildFront() {
    final matched = widget.card.isMatched;
    final glow = _sym.color;
    final r = widget.size * 0.16;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: matched ? glow.withOpacity(0.10) : const Color(0xFF15182C),
        borderRadius: BorderRadius.circular(r),
        border: Border.all(
          color: matched ? glow : glow.withOpacity(0.7),
          width: matched ? 2.2 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: glow.withOpacity(matched ? 0.6 : 0.3),
            blurRadius: matched ? 16 : 8,
            spreadRadius: matched ? 0 : -2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          _sym.icon,
          size: widget.size * 0.46,
          color: glow,
          shadows: [Shadow(color: glow, blurRadius: matched ? 16 : 10)],
        ),
      ),
    );
  }
}

// ─── Overlay Button ─────────────────────────────────────────────────────────

class _OverlayButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OverlayButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
          boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
