import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  LUCKY SPIN WHEEL — Premium Casino-Style Spin Wheel
//  Single-file Flutter implementation with particle effects, physics-based
//  deceleration, CustomPainter rendering, and cinematic atmosphere.
// ═══════════════════════════════════════════════════════════════════════════════

// void main() => runApp(const SpinWheelApp());

class SpinWheelApp extends StatelessWidget {
  const SpinWheelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lucky Spin Wheel',
      debugShowCheckedModeBanner: false,
      // theme: ThemeData.dark().copyWith(
      //   textTheme: TextTheme(
      //     bodyMedium: TextStyle(
      //       decoration: TextDecoration.none
      //     )
      //   ),
      //   scaffoldBackgroundColor: const Color(0xFF050A1A),
      // ),
      theme: ThemeData.dark().copyWith(
        textTheme: TextTheme(
          bodyMedium: TextStyle(decoration: TextDecoration.none),
        ),
      ),
      home: const SpinWheelScreen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Color Palette & Design Tokens
// ─────────────────────────────────────────────────────────────────────────────

class _C {
  static const Color deepSpace = Color(0xFF050A1A);
  static const Color darkNavy = Color(0xFF0A1628);
  static const Color midnightBlue = Color(0xFF0F2045);

  static const Color electricCyan = Color(0xFF00E5FF);
  static const Color iceCyan = Color(0xFF80F0FF);
  static const Color neonBlue = Color(0xFF4D9FFF);
  static const Color gold = Color(0xFFFFD700);
  static const Color darkGold = Color(0xFFB8860B);
  static const Color amber = Color(0xFFFFC107);
  static const Color hotPink = Color(0xFFFF1493);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color neonPurple = Color(0xFFBF00FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Segment Data Model
// ─────────────────────────────────────────────────────────────────────────────

class WheelSegment {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final Color textColor;

  const WheelSegment({
    required this.label,
    required this.icon,
    required this.gradient,
    this.textColor = Colors.white,
  });
}

final List<WheelSegment> _segments = [
  WheelSegment(
    label: '🎰 JACKPOT',
    icon: Icons.diamond_outlined,
    gradient: [const Color(0xFFFFD700), const Color(0xFFFF8C00)],
  ),
  WheelSegment(
    label: '💎 500',
    icon: Icons.monetization_on,
    gradient: [const Color(0xFF00E5FF), const Color(0xFF0077B6)],
  ),
  WheelSegment(
    label: '🔥 200',
    icon: Icons.local_fire_department,
    gradient: [const Color(0xFFFF1493), const Color(0xFF8B0045)],
  ),
  WheelSegment(
    label: '⚡ 100',
    icon: Icons.bolt,
    gradient: [const Color(0xFF39FF14), const Color(0xFF006400)],
  ),
  WheelSegment(
    label: '🌟 50',
    icon: Icons.star,
    gradient: [const Color(0xFFBF00FF), const Color(0xFF4B0082)],
  ),
  WheelSegment(
    label: '🎁 BONUS',
    icon: Icons.card_giftcard,
    gradient: [const Color(0xFFFFC107), const Color(0xFFFF6F00)],
  ),
  WheelSegment(
    label: '💰 300',
    icon: Icons.savings,
    gradient: [const Color(0xFF4D9FFF), const Color(0xFF1A237E)],
  ),
  WheelSegment(
    label: '✨ TRY AGAIN',
    icon: Icons.refresh,
    gradient: [const Color(0xFF607D8B), const Color(0xFF263238)],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Snow Particle
// ─────────────────────────────────────────────────────────────────────────────

class _SnowParticle {
  double x, y, speed, size, opacity, drift;

  _SnowParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.drift,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Energy Trail Particle
// ─────────────────────────────────────────────────────────────────────────────

class _EnergyParticle {
  double angle, radius, speed, size, opacity;
  Color color;

  _EnergyParticle({
    required this.angle,
    required this.radius,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.color,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Sweep Light
// ─────────────────────────────────────────────────────────────────────────────

class _SweepLight {
  double angle, width, speed, opacity;
  Color color;

  _SweepLight({
    required this.angle,
    required this.width,
    required this.speed,
    required this.opacity,
    required this.color,
  });
}

// ═══════════════════════════════════════════════════════════════════════════════
//  MAIN SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class SpinWheelScreen extends StatefulWidget {
  const SpinWheelScreen({super.key});

  @override
  State<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends State<SpinWheelScreen>
    with TickerProviderStateMixin {
  // ── Animation Controllers ──
  late AnimationController _spinController;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _bgController;
  late AnimationController _auraController;
  late AnimationController _lightTrailController;

  // ── Animations ──
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _auraAnimation;

  // ── State ──
  bool _isSpinning = false;
  double _currentAngle = 0.0;
  double _targetAngle = 0.0;
  int _winningIndex = -1;
  final Random _random = Random();

  // ── Particles ──
  final List<_SnowParticle> _snowParticles = [];
  final List<_EnergyParticle> _energyParticles = [];
  final List<_SweepLight> _sweepLights = [];

  @override
  void initState() {
    super.initState();
    _initControllers();
    _initParticles();
  }

  void _initControllers() {
    // Spin controller with custom curve for realistic deceleration
    _spinController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 5500),
          )
          ..addListener(() {
            setState(() {
              // Custom easing: fast start → gradual slowdown → gentle stop
              final t = _spinController.value;
              final eased = _customDeceleration(t);
              _currentAngle = ui.lerpDouble(0, _targetAngle, eased)!;
            });
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _onSpinComplete();
            }
          });

    // Pulse animation for the spin button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Background effect controller
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_updateParticles);

    // Aura animation
    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _auraAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _auraController, curve: Curves.easeInOut),
    );

    // Light trail rotation
    _lightTrailController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  /// Custom deceleration curve simulating realistic friction.
  /// Returns a value in [0, 1] mapping controller progress to spin progress.
  double _customDeceleration(double t) {
    final clamped = t.clamp(0.0, 1.0);
    double result;
    if (clamped < 0.3) {
      // Fast acceleration phase
      final phase = (clamped / 0.3).clamp(0.0, 1.0);
      result = Curves.easeIn.transform(phase) * 0.5;
    } else if (clamped < 0.7) {
      // Constant speed phase
      result = 0.5 + ((clamped - 0.3) / 0.4) * 0.35;
    } else {
      // Deceleration with friction
      final decelT = ((clamped - 0.7) / 0.3).clamp(0.0, 1.0);
      result = 0.85 + Curves.easeOutCubic.transform(decelT) * 0.15;
    }
    return result.clamp(0.0, 1.0);
  }

  void _initParticles() {
    // Snow particles
    for (int i = 0; i < 80; i++) {
      _snowParticles.add(
        _SnowParticle(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          speed: 0.001 + _random.nextDouble() * 0.003,
          size: 1.0 + _random.nextDouble() * 3.0,
          opacity: 0.1 + _random.nextDouble() * 0.6,
          drift: (_random.nextDouble() - 0.5) * 0.002,
        ),
      );
    }

    // Energy trail particles
    for (int i = 0; i < 40; i++) {
      _energyParticles.add(
        _EnergyParticle(
          angle: _random.nextDouble() * 2 * pi,
          radius: 0.2 + _random.nextDouble() * 0.3,
          speed: 0.02 + _random.nextDouble() * 0.04,
          size: 1.0 + _random.nextDouble() * 3.0,
          opacity: 0.2 + _random.nextDouble() * 0.6,
          color: [
            _C.electricCyan,
            _C.neonBlue,
            _C.iceCyan,
            _C.neonPurple,
            _C.gold,
          ][_random.nextInt(5)],
        ),
      );
    }

    // Sweep lights
    for (int i = 0; i < 3; i++) {
      _sweepLights.add(
        _SweepLight(
          angle: i * (2 * pi / 3),
          width: 0.3 + _random.nextDouble() * 0.4,
          speed: 0.015 + _random.nextDouble() * 0.01,
          opacity: 0.08 + _random.nextDouble() * 0.12,
          color: [_C.electricCyan, _C.neonPurple, _C.gold][i],
        ),
      );
    }
  }

  void _updateParticles() {
    if (!_isSpinning) return;

    for (final p in _snowParticles) {
      p.y += p.speed;
      p.x += p.drift + sin(p.y * 10) * 0.0005;
      if (p.y > 1.0) {
        p.y = 0.0;
        p.x = _random.nextDouble();
      }
      if (p.x < 0) p.x = 1.0;
      if (p.x > 1) p.x = 0.0;
    }

    for (final e in _energyParticles) {
      e.angle += e.speed;
      e.opacity = 0.2 + sin(e.angle * 3) * 0.4;
    }

    for (final s in _sweepLights) {
      s.angle += s.speed;
    }

    setState(() {});
  }

  void _startSpin() {
    if (_isSpinning) return;

    HapticFeedback.mediumImpact();

    setState(() {
      _isSpinning = true;
      _winningIndex = _random.nextInt(_segments.length);
    });

    // Calculate target angle: multiple full rotations + segment offset
    final segmentAngle = (2 * pi) / _segments.length;
    final targetSegmentAngle = segmentAngle * _winningIndex;
    // Wheel spins clockwise; pointer is at top (3 o'clock rotated to 12 o'clock)
    // We need to land so that the winning segment is at the top pointer position
    final fullRotations = (5 + _random.nextInt(4)) * 2 * pi;
    _targetAngle =
        fullRotations + (2 * pi - targetSegmentAngle) + segmentAngle / 2;

    _spinController.reset();
    _spinController.forward();

    // Start background animation
    _bgController.repeat();

    // Haptic feedback during spin
    _triggerSpinHaptics();
  }

  void _triggerSpinHaptics() async {
    for (int i = 0; i < 20; i++) {
      if (!_isSpinning) break;
      await Future.delayed(Duration(milliseconds: 100 + i * 30));
      if (mounted && _isSpinning) {
        HapticFeedback.lightImpact();
      }
    }
  }

  // void _onSpinComplete() {
  //   _bgController.stop();
  //   setState(() {
  //     _isSpinning = false;
  //   });
  //   HapticFeedback.heavyImpact();

  //   // Show reward dialog
  //   Future.delayed(const Duration(milliseconds: 500), () {
  //     if (mounted) _showRewardDialog();
  //   });
  // }

  void _onSpinComplete() {
    _bgController.stop();

    final segmentAngle = (2 * pi) / _segments.length;

    // Normalize final wheel angle
    final normalizedAngle = (_currentAngle % (2 * pi) + (2 * pi)) % (2 * pi);

    // Since wheel starts from -pi/2 in painter
    // and pointer is at TOP,
    // shift by pi/2 before calculating index
    final adjustedAngle = (2 * pi - normalizedAngle + pi / 2) % (2 * pi);

    final landedIndex =
        (adjustedAngle / segmentAngle).floor() % _segments.length;

    setState(() {
      _winningIndex = landedIndex;
      _isSpinning = false;
    });

    HapticFeedback.heavyImpact();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _showRewardDialog();
    });
  }

  void _showRewardDialog() {
    final segment = _segments[_winningIndex];
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Reward',
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (ctx, a1, a2) => const SizedBox(),
      transitionBuilder: (ctx, a1, a2, child) {
        final curved = CurvedAnimation(parent: a1, curve: Curves.elasticOut);
        return Transform.scale(
          scale: curved.value,
          child: Opacity(
            opacity: a1.value.clamp(0.0, 1.0),
            child: _RewardDialog(segment: segment),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    _bgController.dispose();
    _auraController.dispose();
    _lightTrailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final wheelSize = size.width * 0.82;

    return Scaffold(
      body: Stack(
        children: [
          // ── Cinematic Background ──
          _buildBackground(size),

          // ── Dynamic Particles (only while spinning) ──
          if (_isSpinning) ...[
            _buildSnowParticles(size),
            _buildEnergyTrails(size),
            _buildSweepLights(size),
          ],

          // ── Main Content ──
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                // ── Title ──
                _buildTitle(),

                const Spacer(flex: 1),

                // ── Wheel Area ──
                _buildWheelArea(wheelSize),

                const Spacer(flex: 1),

                // ── Spin Button ──
                _buildSpinButton(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  BACKGROUND
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildBackground(Size size) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [
                Color.lerp(
                  _C.darkNavy,
                  _C.midnightBlue,
                  _isSpinning ? _glowAnimation.value : 0.3,
                )!,
                _C.deepSpace,
              ],
            ),
          ),
          child: CustomPaint(
            size: size,
            painter: _BackgroundStarsPainter(
              glowValue: _glowAnimation.value,
              isSpinning: _isSpinning,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSnowParticles(Size size) {
    return CustomPaint(
      size: size,
      painter: _SnowPainter(particles: _snowParticles),
    );
  }

  Widget _buildEnergyTrails(Size size) {
    return CustomPaint(
      size: size,
      painter: _EnergyTrailPainter(
        particles: _energyParticles,
        center: Offset(size.width / 2, size.height * 0.44),
      ),
    );
  }

  Widget _buildSweepLights(Size size) {
    return CustomPaint(
      size: size,
      painter: _SweepLightPainter(
        sweepLights: _sweepLights,
        center: Offset(size.width / 2, size.height * 0.44),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  TITLE
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, _) {
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              _C.gold,
              _C.amber,
              _C.gold,
              Color.lerp(_C.gold, _C.white, _glowAnimation.value * 0.3)!,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ).createShader(bounds),
          child: Column(
            children: [
              Text(
                '✦ LUCKY SPIN ✦',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _C.white,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(
                      color: _C.gold.withValues(alpha: 0.8),
                      blurRadius: 20,
                    ),
                    Shadow(
                      color: _C.electricCyan.withValues(alpha: 0.4),
                      blurRadius: 40,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'SPIN TO WIN AMAZING REWARDS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _C.iceCyan.withValues(alpha: 0.8),
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  WHEEL AREA
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildWheelArea(double wheelSize) {
    return SizedBox(
      width: wheelSize + 40,
      height: wheelSize + 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Animated Aura ──
          AnimatedBuilder(
            animation: _auraAnimation,
            builder: (context, _) {
              return Container(
                width: wheelSize + 30 + (_auraAnimation.value * 15),
                height: wheelSize + 30 + (_auraAnimation.value * 15),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isSpinning ? _C.electricCyan : _C.neonBlue)
                          .withValues(
                            alpha: 0.15 + _auraAnimation.value * 0.15,
                          ),
                      blurRadius: 40 + _auraAnimation.value * 20,
                      spreadRadius: 5 + _auraAnimation.value * 10,
                    ),
                    if (_isSpinning)
                      BoxShadow(
                        color: _C.neonPurple.withValues(
                          alpha: 0.1 + _auraAnimation.value * 0.1,
                        ),
                        blurRadius: 60,
                        spreadRadius: 15,
                      ),
                  ],
                ),
              );
            },
          ),

          // ── Rotating Light Trails ──
          if (_isSpinning)
            AnimatedBuilder(
              animation: _lightTrailController,
              builder: (context, _) {
                return Transform.rotate(
                  angle: _lightTrailController.value * 2 * pi,
                  child: CustomPaint(
                    size: Size(wheelSize + 20, wheelSize + 20),
                    painter: _LightTrailPainter(),
                  ),
                );
              },
            ),

          // ── Main Wheel ──
          Transform.rotate(
            angle: _currentAngle,
            child: CustomPaint(
              size: Size(wheelSize, wheelSize),
              painter: _WheelPainter(
                segments: _segments,
                glowValue: _glowAnimation.value,
                isSpinning: _isSpinning,
              ),
            ),
          ),

          // ── Center Hub ──
          _buildCenterHub(wheelSize),

          // ── Top Pointer ──
          Positioned(top: 0, child: _buildPointer()),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  CENTER HUB
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildCenterHub(double wheelSize) {
    final hubSize = wheelSize * 0.18;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        final scale = _isSpinning
            ? 1.0 + sin(_spinController.value * 20) * 0.05
            : 1.0;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: hubSize,
            height: hubSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE0E0E0),
                  const Color(0xFF9E9E9E),
                  const Color(0xFF616161),
                  const Color(0xFF424242),
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: _C.electricCyan.withValues(
                    alpha: _isSpinning ? 0.6 : 0.2,
                  ),
                  blurRadius: _isSpinning ? 25 : 8,
                  spreadRadius: _isSpinning ? 3 : 1,
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _C.gold.withValues(alpha: 0.9),
                    _C.darkGold,
                    const Color(0xFF5D4037),
                  ],
                ),
                border: Border.all(
                  color: _C.gold.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.auto_awesome,
                  color: _C.white,
                  size: hubSize * 0.4,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  POINTER
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildPointer() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, _) {
        return Column(
          children: [
            Container(
              width: 40,
              height: 50,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: _C.gold.withValues(
                      alpha: 0.4 + _glowAnimation.value * 0.4,
                    ),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _PointerPainter(glowValue: _glowAnimation.value),
              ),
            ),
          ],
        );
      },
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  //  SPIN BUTTON
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildSpinButton() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        return GestureDetector(
          onTap: _isSpinning ? null : _startSpin,
          child: Transform.scale(
            scale: _isSpinning ? 1.0 : _pulseAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 200,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isSpinning
                      ? [const Color(0xFF37474F), const Color(0xFF263238)]
                      : [_C.gold, _C.darkGold, const Color(0xFFFF8C00)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_isSpinning ? Colors.transparent : _C.gold)
                        .withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border.all(
                  color: _isSpinning
                      ? _C.white30
                      : _C.gold.withValues(alpha: 0.8),
                  width: 2,
                ),
              ),
              child: Stack(
                children: [
                  // Gloss overlay
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 30,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _C.white.withValues(alpha: 0.3),
                            _C.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isSpinning)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _C.white70,
                            ),
                          )
                        else
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          _isSpinning ? 'SPINNING...' : 'SPIN NOW',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: _isSpinning ? _C.white70 : _C.white,
                            letterSpacing: 3,
                            shadows: _isSpinning
                                ? []
                                : [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.5,
                                      ),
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
        );
      },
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
  final List<WheelSegment> segments;
  final double glowValue;
  final bool isSpinning;

  _WheelPainter({
    required this.segments,
    required this.glowValue,
    required this.isSpinning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = 2 * pi / segments.length;

    // ── Outer Glow ──
    final glowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..color = (isSpinning ? _C.electricCyan : _C.neonBlue).withValues(
        alpha: 0.2 + glowValue * 0.15,
      );
    canvas.drawCircle(center, radius + 5, glowPaint);

    // ── Metallic Rim (outer ring) ──
    _drawMetallicRim(canvas, center, radius);

    // ── Segments ──
    final innerRadius = radius - 14;
    for (int i = 0; i < segments.length; i++) {
      final startAngle = segmentAngle * i - pi / 2;
      _drawSegment(
        canvas,
        center,
        innerRadius,
        startAngle,
        segmentAngle,
        segments[i],
        i,
      );
    }

    // ── Divider Lines ──
    for (int i = 0; i < segments.length; i++) {
      final angle = segmentAngle * i - pi / 2;
      final linePaint = Paint()
        ..color = _C.gold.withValues(alpha: 0.8)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        center,
        Offset(
          center.dx + innerRadius * cos(angle),
          center.dy + innerRadius * sin(angle),
        ),
        linePaint,
      );
    }

    // ── Inner Ring ──
    final innerRingPaint = Paint()
      ..shader =
          SweepGradient(
            colors: [
              _C.gold,
              _C.darkGold,
              _C.gold.withValues(alpha: 0.7),
              _C.darkGold,
              _C.gold,
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: innerRadius * 0.32),
          );
    canvas.drawCircle(
      center,
      innerRadius * 0.32,
      innerRingPaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // ── Gloss Overlay ──
    _drawGlossOverlay(canvas, center, innerRadius);

    // ── Dot lights on rim ──
    _drawRimLights(canvas, center, radius - 7, segments.length * 2);
  }

  void _drawMetallicRim(Canvas canvas, Offset center, double radius) {
    // Outer shadow
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Main metallic rim
    final rimPaint = Paint()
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
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, rimPaint);

    // Inner edge of rim
    canvas.drawCircle(
      center,
      radius - 14,
      Paint()
        ..color = const Color(0xFF2A2A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawSegment(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    WheelSegment segment,
    int index,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Segment gradient
    final segmentPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          segment.gradient[0].withValues(alpha: 0.9),
          segment.gradient[1],
        ],
      ).createShader(rect);

    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, startAngle, sweepAngle, false)
      ..close();

    canvas.drawPath(path, segmentPaint);

    // Segment inner shadow for depth
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
        stops: const [0.5, 1.0],
      ).createShader(rect);
    canvas.drawPath(path, shadowPaint);

    // ── Draw text along segment ──
    final textAngle = startAngle + sweepAngle / 2;
    final textRadius = radius * 0.65;

    canvas.save();
    canvas.translate(
      center.dx + textRadius * cos(textAngle),
      center.dy + textRadius * sin(textAngle),
    );
    canvas.rotate(textAngle + pi / 2);

    // Icon-like indicator (using text rendering since CustomPainter can't render Flutter Icons)
    final iconPainter = TextPainter(
      text: TextSpan(
        text: segment.label.substring(0, 2), // Emoji icon
        style: const TextStyle(fontSize: 20),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(canvas, Offset(-iconPainter.width / 2, -28));

    // Label text
    final textPainter = TextPainter(
      text: TextSpan(
        text: segment.label.substring(2).trim(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: segment.textColor,
          letterSpacing: 1,
          shadows: [
            Shadow(color: Colors.black.withValues(alpha: 0.8), blurRadius: 4),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -4));

    canvas.restore();
  }

  void _drawGlossOverlay(Canvas canvas, Offset center, double radius) {
    final glossPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          _C.white.withValues(alpha: 0.15),
          _C.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(glossPath, glossPaint);
  }

  void _drawRimLights(Canvas canvas, Offset center, double radius, int count) {
    for (int i = 0; i < count; i++) {
      final angle = (2 * pi / count) * i;
      final pos = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );

      // Alternate between gold and cyan
      final isGold = i % 2 == 0;
      final brightness = 0.6 + glowValue * 0.4;

      // Glow
      canvas.drawCircle(
        pos,
        4,
        Paint()
          ..color = (isGold ? _C.gold : _C.electricCyan).withValues(
            alpha: brightness * 0.5,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Dot
      canvas.drawCircle(
        pos,
        2.2,
        Paint()
          ..color = (isGold ? _C.gold : _C.electricCyan).withValues(
            alpha: brightness,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      glowValue != oldDelegate.glowValue ||
      isSpinning != oldDelegate.isSpinning;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pointer Painter
// ─────────────────────────────────────────────────────────────────────────────

class _PointerPainter extends CustomPainter {
  final double glowValue;

  _PointerPainter({required this.glowValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;

    final path = Path()
      ..moveTo(center, size.height)
      ..lineTo(center - 14, 8)
      ..lineTo(center - 8, 0)
      ..lineTo(center + 8, 0)
      ..lineTo(center + 14, 8)
      ..close();

    // Shadow
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Main pointer
    final pointerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_C.gold, const Color(0xFFF5E6A3), _C.darkGold],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, pointerPaint);

    // Outline
    canvas.drawPath(
      path,
      Paint()
        ..color = _C.gold.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = _C.gold.withValues(alpha: glowValue * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8),
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) =>
      glowValue != oldDelegate.glowValue;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Background Stars Painter
// ─────────────────────────────────────────────────────────────────────────────

class _BackgroundStarsPainter extends CustomPainter {
  final double glowValue;
  final bool isSpinning;
  final Random _rand = Random(42);

  _BackgroundStarsPainter({required this.glowValue, required this.isSpinning});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 60; i++) {
      final x = _rand.nextDouble() * size.width;
      final y = _rand.nextDouble() * size.height;
      final starSize = 0.5 + _rand.nextDouble() * 1.5;
      final alpha = 0.2 + _rand.nextDouble() * 0.5;

      canvas.drawCircle(
        Offset(x, y),
        starSize,
        Paint()
          ..color = _C.white.withValues(
            alpha: alpha * (isSpinning ? 0.3 + glowValue * 0.4 : 0.5),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundStarsPainter oldDelegate) =>
      glowValue != oldDelegate.glowValue ||
      isSpinning != oldDelegate.isSpinning;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Snow Painter
// ─────────────────────────────────────────────────────────────────────────────

class _SnowPainter extends CustomPainter {
  final List<_SnowParticle> particles;

  _SnowPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size,
        Paint()
          ..color = _C.white.withValues(alpha: p.opacity * 0.6)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Energy Trail Painter
// ─────────────────────────────────────────────────────────────────────────────

class _EnergyTrailPainter extends CustomPainter {
  final List<_EnergyParticle> particles;
  final Offset center;

  _EnergyTrailPainter({required this.particles, required this.center});

  @override
  void paint(Canvas canvas, Size size) {
    for (final e in particles) {
      final x = center.dx + cos(e.angle) * e.radius * size.width;
      final y = center.dy + sin(e.angle) * e.radius * size.height;

      // Glow
      canvas.drawCircle(
        Offset(x, y),
        e.size * 3,
        Paint()
          ..color = e.color.withValues(alpha: e.opacity * 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, e.size * 2),
      );

      // Core
      canvas.drawCircle(
        Offset(x, y),
        e.size,
        Paint()..color = e.color.withValues(alpha: e.opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnergyTrailPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Sweep Light Painter
// ─────────────────────────────────────────────────────────────────────────────

class _SweepLightPainter extends CustomPainter {
  final List<_SweepLight> sweepLights;
  final Offset center;

  _SweepLightPainter({required this.sweepLights, required this.center});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in sweepLights) {
      final paint = Paint()
        ..shader = SweepGradient(
          center: Alignment(
            (center.dx / size.width) * 2 - 1,
            (center.dy / size.height) * 2 - 1,
          ),
          startAngle: s.angle,
          endAngle: s.angle + s.width,
          colors: [
            s.color.withValues(alpha: 0.0),
            s.color.withValues(alpha: s.opacity),
            s.color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SweepLightPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Light Trail Painter (behind wheel)
// ─────────────────────────────────────────────────────────────────────────────

class _LightTrailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      final angle = (2 * pi / 6) * i;
      final trailPath = Path();
      trailPath.moveTo(center.dx, center.dy);
      trailPath.lineTo(
        center.dx + radius * cos(angle - 0.15),
        center.dy + radius * sin(angle - 0.15),
      );
      trailPath.lineTo(
        center.dx + radius * cos(angle + 0.15),
        center.dy + radius * sin(angle + 0.15),
      );
      trailPath.close();

      final colors = [
        _C.electricCyan,
        _C.neonPurple,
        _C.gold,
        _C.neonBlue,
        _C.hotPink,
        _C.neonGreen,
      ];

      canvas.drawPath(
        trailPath,
        Paint()
          ..color = colors[i].withValues(alpha: 0.08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LightTrailPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════════════════════
//  REWARD DIALOG
// ═══════════════════════════════════════════════════════════════════════════════

class _RewardDialog extends StatefulWidget {
  final WheelSegment segment;

  const _RewardDialog({required this.segment});

  @override
  State<_RewardDialog> createState() => _RewardDialogState();
}

class _RewardDialogState extends State<_RewardDialog>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late AnimationController _particleController;
  final List<_DialogParticle> _particles = [];
  final Random _rand = Random();

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..repeat();

    // Generate celebration particles
    for (int i = 0; i < 30; i++) {
      _particles.add(
        _DialogParticle(
          x: 0.5,
          y: 0.5,
          vx: (_rand.nextDouble() - 0.5) * 0.02,
          vy: -_rand.nextDouble() * 0.015 - 0.005,
          size: 2.0 + _rand.nextDouble() * 4.0,
          opacity: 0.5 + _rand.nextDouble() * 0.5,
          color: [
            _C.gold,
            _C.electricCyan,
            _C.hotPink,
            _C.neonGreen,
            _C.amber,
          ][_rand.nextInt(5)],
        ),
      );
    }

    _particleController.addListener(() {
      for (final p in _particles) {
        p.x += p.vx;
        p.y += p.vy;
        p.vy += 0.0003; // gravity
        p.opacity -= 0.003;
        if (p.opacity < 0) p.opacity = 0;
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(decoration: TextDecoration.none),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Particles
            ...(_particles.where((p) => p.opacity > 0).map((p) {
              return Positioned(
                left: MediaQuery.of(context).size.width * p.x - p.size / 2,
                top: MediaQuery.of(context).size.height * p.y - p.size / 2,
                child: Container(
                  width: p.size,
                  height: p.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.color.withValues(alpha: p.opacity),
                    boxShadow: [
                      BoxShadow(
                        color: p.color.withValues(alpha: p.opacity * 0.5),
                        blurRadius: p.size * 2,
                      ),
                    ],
                  ),
                ),
              );
            })),

            // Dialog card
            Container(
              width: 320,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1A1A3E),
                    const Color(0xFF0D0D2B),
                    const Color(0xFF0A0A20),
                  ],
                ),
                border: Border.all(
                  width: 2,
                  color: _C.gold.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.segment.gradient[0].withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: _C.gold.withValues(alpha: 0.15),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Crown icon
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [_C.gold, _C.amber, _C.gold],
                    ).createShader(bounds),
                    child: const Icon(
                      Icons.emoji_events,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'CONGRATULATIONS!',
                    style: TextStyle(
                      fontSize: 18,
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
                  const SizedBox(height: 20),
                  // Reward display
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          widget.segment.gradient[0].withValues(alpha: 0.3),
                          widget.segment.gradient[1].withValues(alpha: 0.2),
                        ],
                      ),
                      border: Border.all(
                        color: widget.segment.gradient[0].withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'You Won',
                          style: TextStyle(
                            fontSize: 14,
                            color: _C.white70,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, _) {
                            return ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  colors: [_C.white, _C.gold, _C.white],
                                  stops: [
                                    (_shimmerController.value - 0.3).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    _shimmerController.value,
                                    (_shimmerController.value + 0.3).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                  ],
                                ).createShader(bounds);
                              },
                              child: Text(
                                widget.segment.label,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Collect button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [_C.gold, _C.darkGold],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _C.gold.withValues(alpha: 0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'COLLECT REWARD',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Dialog Particle Model
// ─────────────────────────────────────────────────────────────────────────────

class _DialogParticle {
  double x, y, vx, vy, size, opacity;
  Color color;

  _DialogParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.opacity,
    required this.color,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Utility: AnimatedBuilder shorthand (reuses Flutter's AnimatedBuilder)
// ─────────────────────────────────────────────────────────────────────────────
// Note: Flutter's built-in AnimatedBuilder is used throughout.
// The `builder` pattern is used directly for cleaner composition.
