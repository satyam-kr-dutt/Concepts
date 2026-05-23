import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  SPIN WHEEL 6 — Premium Half-Circle Casino Wheel (Bottom-Emerging)
//  Single-file Flutter implementation with floating decorative elements,
//  physics-based spin, CustomPainter, and cinematic atmosphere.
// ═══════════════════════════════════════════════════════════════════════════════

// void main() => runApp(const SpinWheel6App());

class SpinWheel6App extends StatelessWidget {
  const SpinWheel6App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lucky Spin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF030912),
      ),
      home: const SpinWheel6Screen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Design Tokens
// ─────────────────────────────────────────────────────────────────────────────

class _C {
  static const Color bg1 = Color(0xFF030912);
  static const Color bg2 = Color(0xFF0A1628);
  static const Color bg3 = Color(0xFF0F2045);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color iceCyan = Color(0xFF80F0FF);
  static const Color neonBlue = Color(0xFF4D9FFF);
  static const Color gold = Color(0xFFFFD700);
  static const Color darkGold = Color(0xFFB8860B);
  static const Color amber = Color(0xFFFFC107);
  static const Color hotPink = Color(0xFFFF1493);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color neonPurple = Color(0xFFBF00FF);
  static const Color white = Color(0xFFFFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Wheel Segment Model
// ─────────────────────────────────────────────────────────────────────────────

class _Seg {
  final String label;
  final String emoji;
  final List<Color> colors;
  const _Seg(this.label, this.emoji, this.colors);
}

const _kSegments = <_Seg>[
  _Seg('JACKPOT', '🎰', [Color(0xFFFFD700), Color(0xFFFF8C00)]),
  _Seg('500', '💎', [Color(0xFF00E5FF), Color(0xFF0077B6)]),
  _Seg('200', '🔥', [Color(0xFFFF1493), Color(0xFF8B0045)]),
  _Seg('100', '⚡', [Color(0xFF39FF14), Color(0xFF006400)]),
  _Seg('50', '🌟', [Color(0xFFBF00FF), Color(0xFF4B0082)]),
  _Seg('BONUS', '🎁', [Color(0xFFFFC107), Color(0xFFFF6F00)]),
  _Seg('300', '💰', [Color(0xFF4D9FFF), Color(0xFF1A237E)]),
  _Seg('RETRY', '✨', [Color(0xFF546E7A), Color(0xFF263238)]),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Decorative Element Models
// ─────────────────────────────────────────────────────────────────────────────

enum _DecoKind { coin, gem, chip, spark, smoke, streak, particle, glowBar }

class _Deco {
  double x, y, size, opacity, rot, speed, rotSpd, drift;
  _DecoKind kind;
  Color color;
  _Deco({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.rot,
    required this.speed,
    required this.rotSpd,
    required this.drift,
    required this.kind,
    required this.color,
  });
}

class _BgDot {
  double x, y, size, opacity, speed;
  _BgDot({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.speed,
  });
}

// ═══════════════════════════════════════════════════════════════════════════════
//  MAIN SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class SpinWheel6Screen extends StatefulWidget {
  const SpinWheel6Screen({super.key});

  @override
  State<SpinWheel6Screen> createState() => _SpinWheel6ScreenState();
}

class _SpinWheel6ScreenState extends State<SpinWheel6Screen>
    with TickerProviderStateMixin {
  // ── Controllers ──
  late AnimationController _spinCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _decoCtrl; // ticks every frame for particles
  late AnimationController _outerGlowCtrl;

  // ── Derived Animations ──
  late Animation<double> _pulseAnim;
  late Animation<double> _glowAnim;

  // ── State ──
  bool _spinning = false;
  double _angle = 0;
  double _targetAngle = 0;
  int _winIdx = -1;
  final _rng = Random();

  // ── Particle Systems ──
  final List<_Deco> _decos = [];
  final List<_BgDot> _bgDots = [];

  // ─────────────────────────────────────────────────────────────────────────
  //  Lifecycle
  // ─────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _setupControllers();
    _populateDecos();
    _populateBgDots();
    _decoCtrl.repeat(); // continuous ambient animation
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _pulseCtrl.dispose();
    _glowCtrl.dispose();
    _decoCtrl.dispose();
    _outerGlowCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Animation Setup
  // ─────────────────────────────────────────────────────────────────────────

  void _setupControllers() {
    // Spin
    _spinCtrl =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 5500),
          )
          ..addListener(() {
            setState(() {
              _angle = ui.lerpDouble(0, _targetAngle, _decel(_spinCtrl.value))!;
            });
          })
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed) _onSpinDone();
          });

    // Pulse (button + hub)
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 1.0,
      end: 1.07,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Glow
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(
      begin: 0.25,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    // Decoration frame ticker
    _decoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_tickDecos);

    // Outer glow rotation
    _outerGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Deceleration Curve (clamped to [0,1])
  // ─────────────────────────────────────────────────────────────────────────

  double _decel(double t) {
    final c = t.clamp(0.0, 1.0);
    double r;
    if (c < 0.25) {
      r = Curves.easeIn.transform((c / 0.25).clamp(0.0, 1.0)) * 0.45;
    } else if (c < 0.65) {
      r = 0.45 + ((c - 0.25) / 0.4) * 0.38;
    } else {
      final d = ((c - 0.65) / 0.35).clamp(0.0, 1.0);
      r = 0.83 + Curves.easeOutCubic.transform(d) * 0.17;
    }
    return r.clamp(0.0, 1.0);
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Particle Initialization
  // ─────────────────────────────────────────────────────────────────────────

  void _populateDecos() {
    final kinds = _DecoKind.values;
    final colors = [
      _C.gold,
      _C.cyan,
      _C.hotPink,
      _C.neonGreen,
      _C.neonPurple,
      _C.amber,
      _C.neonBlue,
      _C.iceCyan,
    ];
    for (int i = 0; i < 45; i++) {
      _decos.add(
        _Deco(
          x: _rng.nextDouble(),
          y: 0.7 + _rng.nextDouble() * 0.5, // start near/below bottom
          size: 6.0 + _rng.nextDouble() * 18.0,
          opacity: 0.15 + _rng.nextDouble() * 0.65,
          rot: _rng.nextDouble() * 2 * pi,
          speed: 0.0008 + _rng.nextDouble() * 0.0025,
          rotSpd: (_rng.nextDouble() - 0.5) * 0.03,
          drift: (_rng.nextDouble() - 0.5) * 0.001,
          kind: kinds[i % kinds.length],
          color: colors[_rng.nextInt(colors.length)],
        ),
      );
    }
  }

  void _populateBgDots() {
    for (int i = 0; i < 55; i++) {
      _bgDots.add(
        _BgDot(
          x: _rng.nextDouble(),
          y: _rng.nextDouble(),
          size: 0.5 + _rng.nextDouble() * 1.8,
          opacity: 0.15 + _rng.nextDouble() * 0.4,
          speed: 0.0002 + _rng.nextDouble() * 0.0006,
        ),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Particle Tick
  // ─────────────────────────────────────────────────────────────────────────

  void _tickDecos() {
    // Floating decorations rise upward
    for (final d in _decos) {
      d.y -= d.speed;
      d.x += d.drift + sin(d.y * 12) * 0.0003;
      d.rot += d.rotSpd;
      // Recycle off-screen elements
      if (d.y < -0.1) {
        d.y = 1.1 + _rng.nextDouble() * 0.2;
        d.x = _rng.nextDouble();
        d.opacity = 0.15 + _rng.nextDouble() * 0.65;
      }
    }

    // Background dots drift slowly downward
    for (final b in _bgDots) {
      b.y += b.speed;
      if (b.y > 1.05) {
        b.y = -0.05;
        b.x = _rng.nextDouble();
      }
    }

    setState(() {});
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  Spin Logic
  // ─────────────────────────────────────────────────────────────────────────

  void _spin() {
    if (_spinning) return;
    HapticFeedback.mediumImpact();

    setState(() {
      _spinning = true;
      _winIdx = _rng.nextInt(_kSegments.length);
    });

    final seg = (2 * pi) / _kSegments.length;
    final rotations = (5 + _rng.nextInt(4)) * 2 * pi;
    final offset = (2 * pi - seg * (_winIdx + 0.5)) % (2 * pi);
    _targetAngle = rotations + offset;

    _spinCtrl.reset();
    _spinCtrl.forward();
    _hapticBurst();
  }

  void _hapticBurst() async {
    for (int i = 0; i < 22; i++) {
      if (!_spinning || !mounted) return;
      await Future.delayed(Duration(milliseconds: 80 + i * 35));
      if (mounted && _spinning) HapticFeedback.lightImpact();
    }
  }

  void _onSpinDone() {
    HapticFeedback.heavyImpact();
    setState(() => _spinning = false);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _showReward();
    });
  }

  void _showReward() {
    final seg = _kSegments[_winIdx];
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Reward',
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (ctx, a1, a2, _) {
        final scale = CurvedAnimation(parent: a1, curve: Curves.elasticOut);
        return Transform.scale(
          scale: scale.value,
          child: Opacity(
            opacity: a1.value.clamp(0.0, 1.0),
            child: _RewardPopup(seg: seg),
          ),
        );
      },
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final wheelD = screen.width * 1.15;
    final wheelR = wheelD / 2;

    return Scaffold(
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // 1 ── Background
          _buildBg(screen),

          // 2 ── Background ambient dots
          CustomPaint(size: screen, painter: _BgDotPainter(_bgDots)),

          // 3 ── Bottom fog / glow portal
          _buildBottomFog(screen),

          // 4 ── Floating decorations (behind wheel)
          CustomPaint(
            size: screen,
            painter: _DecoPainter(
              decos: _decos.where((d) => d.kind.index.isOdd).toList(),
            ),
          ),

          // 5 ── Outer rotating glow ring
          Positioned(
            bottom: -wheelR - 10,
            left: (screen.width - wheelD - 20) / 2,
            child: AnimatedBuilder(
              animation: _outerGlowCtrl,
              builder: (_, __) => Transform.rotate(
                angle: _outerGlowCtrl.value * 2 * pi,
                child: CustomPaint(
                  size: Size(wheelD + 20, wheelD + 20),
                  painter: _OuterGlowPainter(
                    glow: _glowAnim.value,
                    spinning: _spinning,
                  ),
                ),
              ),
            ),
          ),

          // 6 ── Semi-circle wheel
          Positioned(
            bottom: -wheelR,
            left: (screen.width - wheelD) / 2,
            child: Transform.rotate(
              angle: _angle,
              child: CustomPaint(
                size: Size(wheelD, wheelD),
                painter: _WheelPainter(
                  glow: _glowAnim.value,
                  spinning: _spinning,
                ),
              ),
            ),
          ),

          // 7 ── Center hub (at bottom edge)
          Positioned(
            bottom: -26,
            left: screen.width / 2 - 26,
            child: _buildHub(),
          ),

          // 8 ── Floating decorations (front layer)
          CustomPaint(
            size: screen,
            painter: _DecoPainter(
              decos: _decos.where((d) => d.kind.index.isEven).toList(),
            ),
          ),

          // 9 ── Top pointer
          Positioned(
            bottom: wheelR - 30,
            left: screen.width / 2 - 18,
            child: _buildPointer(),
          ),

          // 10 ── Title
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _buildTitle(),
              ),
            ),
          ),

          // 11 ── Spin button
          Positioned(
            bottom: wheelR + 35,
            left: 0,
            right: 0,
            child: Center(child: _buildSpinButton()),
          ),

          // 12 ── Decorative info strip
          Positioned(
            bottom: wheelR + 110,
            left: 0,
            right: 0,
            child: _buildInfoStrip(),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  WIDGET BUILDERS
  // ═════════════════════════════════════════════════════════════════════════

  // ── Background ──
  Widget _buildBg(Size s) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, __) => Container(
        width: s.width,
        height: s.height,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, 1.0),
            radius: 1.4,
            colors: [
              Color.lerp(
                _C.bg3,
                _C.cyan.withValues(alpha: 0.15),
                _spinning ? _glowAnim.value * 0.5 : 0.1,
              )!,
              _C.bg2,
              _C.bg1,
            ],
            stops: const [0.0, 0.4, 1.0],
          ),
        ),
      ),
    );
  }

  // ── Bottom Fog / Glow Portal ──
  Widget _buildBottomFog(Size s) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: s.height * 0.45,
      child: AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, __) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                _C.cyan.withValues(
                  alpha: _spinning ? 0.08 + _glowAnim.value * 0.06 : 0.04,
                ),
                _C.neonPurple.withValues(alpha: 0.02),
                Colors.transparent,
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  // ── Title ──
  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, __) => ShaderMask(
        shaderCallback: (b) => LinearGradient(
          colors: [
            _C.gold,
            _C.amber,
            _C.gold,
            Color.lerp(_C.gold, _C.white, _glowAnim.value * 0.3)!,
          ],
        ).createShader(b),
        child: Column(
          children: [
            Text(
              '✦ LUCKY SPIN ✦',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: _C.white,
                letterSpacing: 5,
                shadows: [
                  Shadow(color: _C.gold.withValues(alpha: 0.8), blurRadius: 20),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'SPIN THE WHEEL TO WIN BIG',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _C.iceCyan.withValues(alpha: 0.85),
                letterSpacing: 3.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Info Strip ──
  Widget _buildInfoStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _infoChip(Icons.diamond, 'PRIZES', _C.cyan),
        const SizedBox(width: 16),
        _infoChip(Icons.whatshot, 'HOT', _C.hotPink),
        const SizedBox(width: 16),
        _infoChip(Icons.star, 'VIP', _C.gold),
      ],
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Center Hub ──
  Widget _buildHub() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) {
        final sc = _spinning
            ? 1.0 + sin(_spinCtrl.value * 25) * 0.04
            : _pulseAnim.value;
        return Transform.scale(
          scale: sc.clamp(0.85, 1.15),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE8E8E8),
                  const Color(0xFF9E9E9E),
                  const Color(0xFF616161),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: _C.cyan.withValues(alpha: _spinning ? 0.7 : 0.25),
                  blurRadius: _spinning ? 25 : 10,
                  spreadRadius: _spinning ? 4 : 1,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_C.gold.withValues(alpha: 0.9), _C.darkGold],
                ),
                border: Border.all(
                  color: _C.gold.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: const Center(
                child: Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Pointer (downward-pointing triangle at top of semi-circle) ──
  Widget _buildPointer() {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, __) => SizedBox(
        width: 36,
        height: 48,
        child: CustomPaint(painter: _PointerPainter(glow: _glowAnim.value)),
      ),
    );
  }

  // ── Spin Button ──
  Widget _buildSpinButton() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) => GestureDetector(
        onTap: _spinning ? null : _spin,
        child: Transform.scale(
          scale: _spinning ? 1.0 : _pulseAnim.value,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 210,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(29),
              gradient: LinearGradient(
                colors: _spinning
                    ? [const Color(0xFF37474F), const Color(0xFF263238)]
                    : [_C.gold, _C.darkGold, const Color(0xFFFF8C00)],
              ),
              boxShadow: [
                if (!_spinning)
                  BoxShadow(
                    color: _C.gold.withValues(alpha: 0.5),
                    blurRadius: 22,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: _spinning
                    ? Colors.white24
                    : _C.gold.withValues(alpha: 0.7),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                // Gloss
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 28,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(29),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.28),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_spinning)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white54,
                          ),
                        )
                      else
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        _spinning ? 'SPINNING...' : 'SPIN NOW',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: _spinning ? Colors.white54 : _C.white,
                          letterSpacing: 3,
                          shadows: _spinning
                              ? []
                              : [
                                  const Shadow(
                                    color: Colors.black54,
                                    blurRadius: 4,
                                  ),
                                ],
                        ),
                      ),
                    ],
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

// ═══════════════════════════════════════════════════════════════════════════════
//  CUSTOM PAINTERS
// ═══════════════════════════════════════════════════════════════════════════════

// ─────────────────────────────────────────────────────────────────────────────
//  Wheel Painter
// ─────────────────────────────────────────────────────────────────────────────

class _WheelPainter extends CustomPainter {
  final double glow;
  final bool spinning;
  _WheelPainter({required this.glow, required this.spinning});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final segAng = 2 * pi / _kSegments.length;

    // ── Outer glow ──
    canvas.drawCircle(
      c,
      r + 4,
      Paint()
        ..color = (spinning ? _C.cyan : _C.neonBlue).withValues(
          alpha: 0.15 + glow * 0.1,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // ── Metallic rim ──
    _paintRim(canvas, c, r);

    // ── Segments ──
    final inner = r - 14;
    for (int i = 0; i < _kSegments.length; i++) {
      _paintSegment(canvas, c, inner, segAng * i - pi / 2, segAng, i);
    }

    // ── Dividers ──
    final divPaint = Paint()
      ..color = _C.gold.withValues(alpha: 0.8)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < _kSegments.length; i++) {
      final a = segAng * i - pi / 2;
      canvas.drawLine(
        c,
        Offset(c.dx + inner * cos(a), c.dy + inner * sin(a)),
        divPaint,
      );
    }

    // ── Gloss overlay ──
    canvas.drawCircle(
      c.translate(0, -inner * 0.2),
      inner * 0.85,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.6),
          radius: 0.9,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: inner)),
    );

    // ── Rim lights ──
    _paintRimLights(canvas, c, r - 7, _kSegments.length * 2);
  }

  void _paintRim(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [
            const Color(0xFFD4AF37),
            const Color(0xFFF5E6A3),
            const Color(0xFFB8860B),
            const Color(0xFFF5E6A3),
            const Color(0xFFD4AF37),
            const Color(0xFF8B6914),
            const Color(0xFFF5E6A3),
            const Color(0xFFD4AF37),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r - 14,
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintSegment(
    Canvas canvas,
    Offset c,
    double r,
    double start,
    double sweep,
    int i,
  ) {
    final seg = _kSegments[i];
    final rect = Rect.fromCircle(center: c, radius: r);

    final path = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(rect, start, sweep, false)
      ..close();

    // Gradient fill
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: [seg.colors[0].withValues(alpha: 0.92), seg.colors[1]],
        ).createShader(rect),
    );

    // Inner depth shadow
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.25)],
          stops: const [0.45, 1.0],
        ).createShader(rect),
    );

    // ── Text + Emoji ──
    final midAngle = start + sweep / 2;
    final textR = r * 0.65;
    canvas.save();
    canvas.translate(
      c.dx + textR * cos(midAngle),
      c.dy + textR * sin(midAngle),
    );
    canvas.rotate(midAngle + pi / 2);

    final emojiTp = TextPainter(
      text: TextSpan(text: seg.emoji, style: const TextStyle(fontSize: 20)),
      textDirection: TextDirection.ltr,
    )..layout();
    emojiTp.paint(canvas, Offset(-emojiTp.width / 2, -28));

    final labelTp = TextPainter(
      text: TextSpan(
        text: seg.label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1,
          shadows: [
            Shadow(color: Colors.black.withValues(alpha: 0.8), blurRadius: 4),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelTp.paint(canvas, Offset(-labelTp.width / 2, -4));

    canvas.restore();
  }

  void _paintRimLights(Canvas canvas, Offset c, double r, int n) {
    for (int i = 0; i < n; i++) {
      final a = (2 * pi / n) * i;
      final pos = Offset(c.dx + r * cos(a), c.dy + r * sin(a));
      final isG = i.isEven;
      final alpha = (0.55 + glow * 0.45).clamp(0.0, 1.0);
      canvas.drawCircle(
        pos,
        3.5,
        Paint()
          ..color = (isG ? _C.gold : _C.cyan).withValues(alpha: alpha * 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawCircle(
        pos,
        2.0,
        Paint()..color = (isG ? _C.gold : _C.cyan).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      glow != old.glow || spinning != old.spinning;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Outer Glow Painter (rotating ring behind wheel)
// ─────────────────────────────────────────────────────────────────────────────

class _OuterGlowPainter extends CustomPainter {
  final double glow;
  final bool spinning;
  _OuterGlowPainter({required this.glow, required this.spinning});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Rotating gradient arcs
    for (int i = 0; i < 4; i++) {
      final a = (pi / 2) * i;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a,
        pi / 4,
        false,
        Paint()
          ..color = [
            _C.cyan,
            _C.neonPurple,
            _C.gold,
            _C.hotPink,
          ][i].withValues(alpha: spinning ? 0.12 + glow * 0.08 : 0.04)
          ..strokeWidth = 8
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
  }

  @override
  bool shouldRepaint(_OuterGlowPainter old) =>
      glow != old.glow || spinning != old.spinning;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pointer Painter (downward-pointing golden arrow)
// ─────────────────────────────────────────────────────────────────────────────

class _PointerPainter extends CustomPainter {
  final double glow;
  _PointerPainter({required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Downward-pointing triangle
    final path = Path()
      ..moveTo(cx, size.height) // bottom tip
      ..lineTo(cx - 15, 6)
      ..lineTo(cx - 9, 0)
      ..lineTo(cx + 9, 0)
      ..lineTo(cx + 15, 6)
      ..close();

    // Shadow
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Gold gradient fill
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_C.gold, const Color(0xFFF5E6A3), _C.darkGold],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Outline
    canvas.drawPath(
      path,
      Paint()
        ..color = _C.gold.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Glow aura
    canvas.drawPath(
      path,
      Paint()
        ..color = _C.gold.withValues(alpha: glow * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) => glow != old.glow;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Background Dot Painter
// ─────────────────────────────────────────────────────────────────────────────

class _BgDotPainter extends CustomPainter {
  final List<_BgDot> dots;
  _BgDotPainter(this.dots);

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in dots) {
      canvas.drawCircle(
        Offset(d.x * size.width, d.y * size.height),
        d.size,
        Paint()
          ..color = Colors.white.withValues(alpha: d.opacity.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(_BgDotPainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Decorative Element Painter (coins, gems, chips, sparks, etc.)
// ─────────────────────────────────────────────────────────────────────────────

class _DecoPainter extends CustomPainter {
  final List<_Deco> decos;
  _DecoPainter({required this.decos});

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in decos) {
      final x = d.x * size.width;
      final y = d.y * size.height;
      final alpha = d.opacity.clamp(0.0, 1.0);
      if (alpha <= 0.01) continue;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(d.rot);

      switch (d.kind) {
        case _DecoKind.coin:
          _drawCoin(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.gem:
          _drawGem(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.chip:
          _drawChip(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.spark:
          _drawSpark(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.smoke:
          _drawSmoke(canvas, d.size, alpha);
          break;
        case _DecoKind.streak:
          _drawStreak(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.particle:
          _drawParticle(canvas, d.size, alpha, d.color);
          break;
        case _DecoKind.glowBar:
          _drawGlowBar(canvas, d.size, alpha, d.color);
          break;
      }

      canvas.restore();
    }
  }

  void _drawCoin(Canvas canvas, double s, double a, Color c) {
    // Outer coin
    canvas.drawCircle(
      Offset.zero,
      s,
      Paint()
        ..color = _C.gold.withValues(alpha: a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.3),
    );
    canvas.drawCircle(
      Offset.zero,
      s,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _C.gold.withValues(alpha: a),
            _C.darkGold.withValues(alpha: a),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: s)),
    );
    // Inner ring
    canvas.drawCircle(
      Offset.zero,
      s * 0.65,
      Paint()
        ..color = _C.amber.withValues(alpha: a * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // $ symbol
    final tp = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          fontSize: s * 0.9,
          fontWeight: FontWeight.w900,
          color: Colors.white.withValues(alpha: a * 0.8),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }

  void _drawGem(Canvas canvas, double s, double a, Color c) {
    final path = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.55, -s * 0.15)
      ..lineTo(s * 0.4, s * 0.6)
      ..lineTo(-s * 0.4, s * 0.6)
      ..lineTo(-s * 0.55, -s * 0.15)
      ..close();

    // Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = c.withValues(alpha: a * 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.5),
    );

    // Fill
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            c.withValues(alpha: a),
            c.withValues(alpha: a * 0.5),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: s)),
    );

    // Facet line
    canvas.drawLine(
      Offset(-s * 0.55, -s * 0.15),
      Offset(s * 0.55, -s * 0.15),
      Paint()
        ..color = Colors.white.withValues(alpha: a * 0.4)
        ..strokeWidth = 0.8,
    );

    // Outline
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: a * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  void _drawChip(Canvas canvas, double s, double a, Color c) {
    // Casino chip body
    canvas.drawCircle(
      Offset.zero,
      s,
      Paint()
        ..color = c.withValues(alpha: a * 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.4),
    );
    canvas.drawCircle(
      Offset.zero,
      s,
      Paint()..color = c.withValues(alpha: a * 0.85),
    );
    // Inner ring
    canvas.drawCircle(
      Offset.zero,
      s * 0.7,
      Paint()
        ..color = Colors.white.withValues(alpha: a * 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Cross stripes
    for (int i = 0; i < 4; i++) {
      final angle = (pi / 4) * i;
      canvas.drawLine(
        Offset(cos(angle) * s * 0.75, sin(angle) * s * 0.75),
        Offset(cos(angle) * s, sin(angle) * s),
        Paint()
          ..color = Colors.white.withValues(alpha: a * 0.35)
          ..strokeWidth = 2.0,
      );
      canvas.drawLine(
        Offset(-cos(angle) * s * 0.75, -sin(angle) * s * 0.75),
        Offset(-cos(angle) * s, -sin(angle) * s),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35 * a)
          ..strokeWidth = 2.0,
      );
    }
  }

  void _drawSpark(Canvas canvas, double s, double a, Color c) {
    // 4-point star
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = (pi / 2) * i - pi / 2;
      final outerX = cos(angle) * s;
      final outerY = sin(angle) * s;
      final innerAngle = angle + pi / 4;
      final innerX = cos(innerAngle) * s * 0.3;
      final innerY = sin(innerAngle) * s * 0.3;
      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();

    // Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = c.withValues(alpha: a * 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.6),
    );
    // Fill
    canvas.drawPath(path, Paint()..color = c.withValues(alpha: a));
    // Bright center
    canvas.drawCircle(
      Offset.zero,
      s * 0.15,
      Paint()..color = Colors.white.withValues(alpha: a * 0.9),
    );
  }

  void _drawSmoke(Canvas canvas, double s, double a) {
    canvas.drawCircle(
      Offset.zero,
      s * 1.5,
      Paint()
        ..color = _C.cyan.withValues(alpha: a * 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 1.2),
    );
  }

  void _drawStreak(Canvas canvas, double s, double a, Color c) {
    canvas.drawLine(
      Offset(0, -s * 1.5),
      Offset(0, s * 1.5),
      Paint()
        ..color = c.withValues(alpha: a * 0.5)
        ..strokeWidth = 1.5
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.3),
    );
    canvas.drawLine(
      Offset(0, -s),
      Offset(0, s),
      Paint()
        ..color = c.withValues(alpha: a * 0.8)
        ..strokeWidth = 0.8,
    );
  }

  void _drawParticle(Canvas canvas, double s, double a, Color c) {
    canvas.drawCircle(
      Offset.zero,
      s * 0.5,
      Paint()
        ..color = c.withValues(alpha: a * 0.4)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.5),
    );
    canvas.drawCircle(
      Offset.zero,
      s * 0.2,
      Paint()..color = c.withValues(alpha: a),
    );
  }

  void _drawGlowBar(Canvas canvas, double s, double a, Color c) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 2.5, height: s * 0.5),
      Radius.circular(s * 0.25),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = c.withValues(alpha: a * 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.5),
    );
    canvas.drawRRect(rect, Paint()..color = c.withValues(alpha: a * 0.6));
  }

  @override
  bool shouldRepaint(_DecoPainter old) => true;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  REWARD POPUP
// ═══════════════════════════════════════════════════════════════════════════════

class _RewardPopup extends StatefulWidget {
  final _Seg seg;
  const _RewardPopup({required this.seg});

  @override
  State<_RewardPopup> createState() => _RewardPopupState();
}

class _RewardPopupState extends State<_RewardPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(decoration: TextDecoration.none),
      child: Center(
        child: Container(
          width: 310,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1A3E), Color(0xFF0D0D2B), Color(0xFF0A0A20)],
            ),
            border: Border.all(width: 2, color: _C.gold.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: widget.seg.colors[0].withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: _C.gold.withValues(alpha: 0.12),
                blurRadius: 50,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trophy icon
              ShaderMask(
                shaderCallback: (b) => LinearGradient(
                  colors: [_C.gold, _C.amber, _C.gold],
                ).createShader(b),
                child: const Icon(
                  Icons.emoji_events,
                  size: 56,
                  color: _C.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'CONGRATULATIONS!',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: _C.gold,
                  letterSpacing: 3,
                  shadows: [
                    Shadow(
                      color: _C.gold.withValues(alpha: 0.6),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Reward card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [
                      widget.seg.colors[0].withValues(alpha: 0.25),
                      widget.seg.colors[1].withValues(alpha: 0.15),
                    ],
                  ),
                  border: Border.all(
                    color: widget.seg.colors[0].withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'You Won',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.7),
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedBuilder(
                      animation: _shimmer,
                      builder: (_, __) => ShaderMask(
                        shaderCallback: (b) {
                          final v = _shimmer.value;
                          return LinearGradient(
                            colors: const [_C.white, _C.gold, _C.white],
                            stops: [
                              (v - 0.3).clamp(0.0, 1.0),
                              v,
                              (v + 0.3).clamp(0.0, 1.0),
                            ],
                          ).createShader(b);
                        },
                        child: Text(
                          '${widget.seg.emoji} ${widget.seg.label}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: _C.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Collect button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [_C.gold, _C.darkGold],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _C.gold.withValues(alpha: 0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'COLLECT REWARD',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: _C.white,
                        letterSpacing: 2,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
