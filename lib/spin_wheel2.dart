import 'dart:math';
import 'package:flutter/material.dart';


class LuckyWheelApp extends StatelessWidget {
  const LuckyWheelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lucky Wheel',
      theme: ThemeData(fontFamily: 'serif'),
      home: const LuckyWheelScreen(),
    );
  }
}

// ─── Wheel Segment Data ───────────────────────────────────────────────────────

class WheelSegment {
  final String label;
  final Color color;
  final Color darkColor;
  final IconData icon;
  final Color iconColor;

  const WheelSegment({
    required this.label,
    required this.color,
    required this.darkColor,
    required this.icon,
    required this.iconColor,
  });
}

 List<WheelSegment> kSegments = [
  WheelSegment(
    label: '3',
    color: Color(0xFFD32F2F),
    darkColor: Color(0xFF8B0000),
    icon: Icons.vpn_key_rounded,
    iconColor: Color(0xFFFFD700),
  ),
  WheelSegment(
    label: '5',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.fast_forward_rounded,
    iconColor: Color(0xFFFFD700),
  ),
  WheelSegment(
    label: '8',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.diamond_outlined,
    iconColor: Color(0xFF4CAF50),
  ),
  WheelSegment(
    label: '2',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.fast_forward_rounded,
    iconColor: Color(0xFFFFD700),
  ),
  WheelSegment(
    label: '5K',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.military_tech_rounded,
    iconColor: Color(0xFFC0C0C0),
  ),
  WheelSegment(
    label: '1',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.fast_forward_rounded,
    iconColor: Color(0xFFFFD700),
  ),
  WheelSegment(
    label: '4',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.diamond_outlined,
    iconColor: Color(0xFF4CAF50),
  ),
  WheelSegment(
    label: '2K',
    color: Color(0xFF37474F),
    darkColor: Color(0xFF1C2C35),
    icon: Icons.military_tech_rounded,
    iconColor: Color(0xFFC0C0C0),
  ),
];

// ─── Main Screen ─────────────────────────────────────────────────────────────

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _spinAnim;

  double _currentAngle = 0;
  bool _isSpinning = false;
  String? _resultLabel;

  static const int _numSegments = 8;
  static const double _segmentAngle = 2 * pi / _numSegments;

  void _spin() {
    if (_isSpinning) return;
    setState(() {
      _isSpinning = true;
      _resultLabel = null;
    });

    final rand = Random();
    // random full rotations (5-10) + random segment landing
    final extraSpins = (rand.nextInt(6) + 5) * 2 * pi;
    final landingSegment = rand.nextInt(_numSegments);
    final landingAngle = landingSegment * _segmentAngle;
    final totalRotation = extraSpins + landingAngle;

    _spinAnim = Tween<double>(
      begin: _currentAngle,
      end: _currentAngle + totalRotation,
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    ));

    _ctrl.duration = const Duration(milliseconds: 4500);
    _ctrl.reset();
    _ctrl.forward().then((_) {
      _currentAngle = (_currentAngle + totalRotation) % (2 * pi);
      // Determine which segment is at top (pointer at top = angle 0)
      final normalised = _currentAngle % (2 * pi);
      final idx = (_numSegments - (normalised / _segmentAngle).floor()) % _numSegments;
      setState(() {
        _isSpinning = false;
        _resultLabel = kSegments[idx % _numSegments].label;
      });
      _showResultDialog(kSegments[idx % _numSegments]);
    });
  }

  void _showResultDialog(WheelSegment seg) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => _ResultDialog(segment: seg),
    );
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _spinAnim = Tween<double>(begin: 0, end: 0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background ──────────────────────────────────────────────────
          _ArcticBackground(),

          // ── Top HUD ─────────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                _TopHud(),
                const SizedBox(height: 16),

                // ── Title ─────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (r) => const LinearGradient(
                              colors: [Color(0xFFFFE57F), Color(0xFFFFA000)],
                            ).createShader(r),
                            child: const Text(
                              'LUCKY WHEEL',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade700,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('?',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'TRY YOUR LUCK — SPIN AND WIN BIG EVERY DAY',
                        style: TextStyle(
                          color: Color(0xFFB0BEC5),
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Wheel + Button ───────────────────────────────────────────────
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 100),
                _WheelWithPointer(
                  spinAnimation: _spinAnim,
                  controller: _ctrl,
                ),
                const SizedBox(height: 32),
                _SpinButton(onTap: _spin, isSpinning: _isSpinning),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // ── Bottom badge ────────────────────────────────────────────────
          Positioned(
            bottom: 20,
            left: 20,
            child: _PlayerBadge(),
          ),
        ],
      ),
    );
  }
}

// ─── Arctic Gradient Background ──────────────────────────────────────────────

class _ArcticBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D2137),
            Color(0xFF1A4060),
            Color(0xFF2D7BA8),
            Color(0xFF4EA8C8),
            Color(0xFF7DCCE0),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
      ),
      child: CustomPaint(painter: _SnowPainter()),
    );
  }
}

class _SnowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.25);
    final r = Random(42);
    for (int i = 0; i < 80; i++) {
      final x = r.nextDouble() * size.width;
      final y = r.nextDouble() * size.height;
      final radius = r.nextDouble() * 2.5 + 0.5;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
    // Ice/mountain silhouette at bottom
    final pathPaint = Paint()..color = const Color(0xFF1A5070).withOpacity(0.5);
    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.1, size.height * 0.55)
      ..lineTo(size.width * 0.22, size.height * 0.65)
      ..lineTo(size.width * 0.35, size.height * 0.48)
      ..lineTo(size.width * 0.5, size.height * 0.62)
      ..lineTo(size.width * 0.65, size.height * 0.44)
      ..lineTo(size.width * 0.8, size.height * 0.58)
      ..lineTo(size.width, size.height * 0.52)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Wheel With Pointer ───────────────────────────────────────────────────────

class _WheelWithPointer extends StatelessWidget {
  final Animation<double> spinAnimation;
  final AnimationController controller;

  const _WheelWithPointer({
    required this.spinAnimation,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.82;
    return SizedBox(
      width: size,
      height: size + 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pointer (arrow) at top
          Positioned(
            top: 0,
            child: _GoldenPointer(),
          ),
          // The spinning wheel
          Positioned(
            top: 24,
            child: AnimatedBuilder(
              animation: spinAnimation,
              builder: (_, __) {
                return Transform.rotate(
                  angle: spinAnimation.value,
                  child: _WheelBody(size: size - 8),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldenPointer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(50, 48),
      painter: _PointerPainter(),
    );
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE57F), Color(0xFFFFA000), Color(0xFFE65100)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);

    // Gloss line
    final glossPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.35, 4),
        Offset(size.width * 0.5, size.height * 0.7), glossPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Wheel Body ───────────────────────────────────────────────────────────────

class _WheelBody extends StatelessWidget {
  final double size;
  const _WheelBody({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WheelPainter(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Segment icons & labels
            ...List.generate(kSegments.length, (i) {
              final angle = i * (2 * pi / kSegments.length) - pi / 2 +
                  (pi / kSegments.length);
              final r = size * 0.30;
              final x = size / 2 + r * cos(angle) - 20;
              final y = size / 2 + r * sin(angle) - 20;
              return Positioned(
                left: x,
                top: y,
                child: Transform.rotate(
                  angle: angle + pi / 2,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(kSegments[i].icon,
                            color: kSegments[i].iconColor, size: 18),
                        Text(
                          kSegments[i].label,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                  offset: const Offset(0, 1))
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            // Center hub
            _CenterHub(size: size * 0.22),
          ],
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final n = kSegments.length;
    final sweep = 2 * pi / n;

    // Outer glow ring
    final glowPaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius - 4, glowPaint);

    // Outer steel rim
    final rimPaint = Paint()
      ..shader = RadialGradient(colors: [
        const Color(0xFF90A4AE),
        const Color(0xFF455A64),
        const Color(0xFF263238),
      ]).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, rimPaint);

    // Ice/icicle texture overlay ring
    final icePaint = Paint()
      ..color = Colors.lightBlueAccent.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.12;
    canvas.drawCircle(center, radius - radius * 0.06, icePaint);

    // Draw segments
    for (int i = 0; i < n; i++) {
      final startAngle = i * sweep - pi / 2;
      final seg = kSegments[i];

      // Segment fill
      final segPaint = Paint()
        ..shader = RadialGradient(
          colors: [seg.color, seg.darkColor],
          center: Alignment.center,
          radius: 1.1,
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.85));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.85),
        startAngle,
        sweep,
        true,
        segPaint,
      );

      // Divider lines
      final linePaint = Paint()
        ..color = const Color(0xFF78909C)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final dx = cos(startAngle) * radius * 0.85;
      final dy = sin(startAngle) * radius * 0.85;
      canvas.drawLine(center, center + Offset(dx, dy), linePaint);

      // Segment edge highlight
      final edgePaint = Paint()
        ..color = Colors.white.withOpacity(0.06)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.84),
        startAngle,
        sweep,
        false,
        edgePaint,
      );
    }

    // Inner grey ring separator
    final innerRimPaint = Paint()
      ..color = const Color(0xFF546E7A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius * 0.45, innerRimPaint);

    // Bolt decorations on outer rim
    final boltPaint = Paint()..color = const Color(0xFF607D8B);
    for (int i = 0; i < n * 2; i++) {
      final a = i * pi / n;
      final bx = center.dx + (radius - 10) * cos(a);
      final by = center.dy + (radius - 10) * sin(a);
      canvas.drawCircle(Offset(bx, by), 3, boltPaint);
      // Highlight
      canvas.drawCircle(Offset(bx - 1, by - 1), 1.2,
          Paint()..color = Colors.white.withOpacity(0.4));
    }

    // Ice drops at bottom illusion (overlay)
    final iceDripPaint = Paint()
      ..color = const Color(0xAA90D8EF)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 6; i++) {
      final a = (i * pi / 3) + pi / 6;
      final ex = center.dx + (radius - 2) * cos(a);
      final ey = center.dy + (radius - 2) * sin(a);
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(ex, ey),
            width: 6,
            height: 12 + i * 2.0),
        iceDripPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CenterHub extends StatelessWidget {
  final double size;
  const _CenterHub({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFCFD8DC), Color(0xFF78909C), Color(0xFF37474F)],
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 16,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: -2,
            offset: const Offset(-3, -3),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xFFECEFF1), Color(0xFFB0BEC5)],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Spin Button ─────────────────────────────────────────────────────────────

class _SpinButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isSpinning;

  const _SpinButton({required this.onTap, required this.isSpinning});

  @override
  State<_SpinButton> createState() => _SpinButtonState();
}

class _SpinButtonState extends State<_SpinButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.97, end: 1.03)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => Transform.scale(
        scale: widget.isSpinning ? 1.0 : _pulse.value,
        child: child,
      ),
      child: GestureDetector(
        onTap: widget.isSpinning ? null : widget.onTap,
        child: Container(
          width: 240,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: widget.isSpinning
                ? const LinearGradient(
                    colors: [Color(0xFF546E7A), Color(0xFF37474F)])
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF76D275),
                      Color(0xFF4CAF50),
                      Color(0xFF2E7D32),
                    ],
                  ),
            boxShadow: widget.isSpinning
                ? []
                : [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.6),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
            border: Border.all(
              color: widget.isSpinning
                  ? Colors.transparent
                  : const Color(0xFF81C784),
              width: 1.5,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Top gloss
              Positioned(
                top: 0,
                left: 20,
                right: 20,
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                widget.isSpinning ? 'SPINNING...' : 'BASIC SPIN',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  shadows: [
                    Shadow(
                        color: Colors.black38,
                        offset: Offset(0, 2),
                        blurRadius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Top HUD ──────────────────────────────────────────────────────────────────

class _TopHud extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Back button
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
          const Spacer(),
          // Resource chips
          _ResourceChip(
              icon: Icons.local_fire_department_rounded,
              value: '15',
              color: const Color(0xFFFF6F00)),
          const SizedBox(width: 6),
          _ResourceChip(
              icon: Icons.radio_button_checked,
              value: '6.6K',
              color: const Color(0xFF90A4AE)),
          const SizedBox(width: 6),
          _ResourceChip(
              icon: Icons.construction_rounded,
              value: '28.6K',
              color: const Color(0xFFFF8F00)),
          const SizedBox(width: 6),
          _ResourceChip(
              icon: Icons.fast_forward_rounded,
              value: '0',
              color: const Color(0xFF4FC3F7)),
          const SizedBox(width: 8),
          const Icon(Icons.settings_rounded, color: Colors.white70, size: 26),
        ],
      ),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _ResourceChip(
      {required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 4),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─── Player Badge ─────────────────────────────────────────────────────────────

class _PlayerBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD32F2F), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text('GATOR TRAITOR',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 13)),
          SizedBox(height: 2),
          Text('GATO',
              style: TextStyle(
                  color: Color(0xFFEF9A9A),
                  fontSize: 11,
                  letterSpacing: 1.5)),
        ],
      ),
    );
  }
}

// ─── Result Dialog ────────────────────────────────────────────────────────────

class _ResultDialog extends StatelessWidget {
  final WheelSegment segment;
  const _ResultDialog({required this.segment});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C3A4A), Color(0xFF0D2137)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFD700), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                      colors: [Color(0xFFFFE57F), Color(0xFFFFA000)])
                  .createShader(r),
              child: const Text('YOU WON!',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: Colors.white)),
            ),
            const SizedBox(height: 20),
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: segment.color.withOpacity(0.2),
                border: Border.all(color: segment.iconColor, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(segment.icon, color: segment.iconColor, size: 36),
                  Text(segment.label,
                      style: TextStyle(
                          color: segment.iconColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 20)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF76D275), Color(0xFF2E7D32)]),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF4CAF50).withOpacity(0.5),
                        blurRadius: 16,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: const Text('CLAIM REWARD',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}