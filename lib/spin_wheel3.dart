import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const LuckyWheelApp3());
}

class LuckyWheelApp3 extends StatelessWidget {
  const LuckyWheelApp3({super.key});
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

// ─── Segment Data ─────────────────────────────────────────────────────────────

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

const List<WheelSegment> kSegments = [
  WheelSegment(label: '3',  color: Color(0xFFB71C1C), darkColor: Color(0xFF7F0000), icon: Icons.vpn_key_rounded,        iconColor: Color(0xFFFFD700)),
  WheelSegment(label: '5',  color: Color(0xFF1A3A50), darkColor: Color(0xFF0D1F2D), icon: Icons.fast_forward_rounded,   iconColor: Color(0xFFFFE082)),
  WheelSegment(label: '8',  color: Color(0xFF1B4A6B), darkColor: Color(0xFF0A2840), icon: Icons.diamond_outlined,       iconColor: Color(0xFF80DEEA)),
  WheelSegment(label: '2',  color: Color(0xFF1A3A50), darkColor: Color(0xFF0D1F2D), icon: Icons.fast_forward_rounded,   iconColor: Color(0xFFFFE082)),
  WheelSegment(label: '5K', color: Color(0xFF1B3D5C), darkColor: Color(0xFF0D2233), icon: Icons.military_tech_rounded,  iconColor: Color(0xFFCFD8DC)),
  WheelSegment(label: '1',  color: Color(0xFF1A3A50), darkColor: Color(0xFF0D1F2D), icon: Icons.fast_forward_rounded,   iconColor: Color(0xFFFFE082)),
  WheelSegment(label: '4',  color: Color(0xFF1B4A6B), darkColor: Color(0xFF0A2840), icon: Icons.diamond_outlined,       iconColor: Color(0xFF80DEEA)),
  WheelSegment(label: '2K', color: Color(0xFF1B3D5C), darkColor: Color(0xFF0D2233), icon: Icons.military_tech_rounded,  iconColor: Color(0xFFCFD8DC)),
];

// ─── Snow Particle ─────────────────────────────────────────────────────────────

class SnowParticle {
  double x, y, radius, speed, opacity, drift;
  SnowParticle(Random r, double w, double h)
      : x = r.nextDouble() * w,
        y = r.nextDouble() * h,
        radius = r.nextDouble() * 3.5 + 0.8,
        speed = r.nextDouble() * 1.2 + 0.4,
        opacity = r.nextDouble() * 0.7 + 0.3,
        drift = (r.nextDouble() - 0.5) * 0.6;
}

class CloudBlob {
  double x, y, w, h, opacity, speed;
  CloudBlob(Random r, double sw, double sh)
      : x = r.nextDouble() * sw,
        y = r.nextDouble() * sh * 0.55,
        w = r.nextDouble() * 220 + 120,
        h = r.nextDouble() * 80 + 40,
        opacity = r.nextDouble() * 0.18 + 0.06,
        speed = r.nextDouble() * 0.15 + 0.04;
}

// ─── Main Screen ─────────────────────────────────────────────────────────────

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});
  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen>
    with TickerProviderStateMixin {
  late AnimationController _spinCtrl;
  late AnimationController _envCtrl; // drives snow + clouds
  late Animation<double> _spinAnim;

  double _currentAngle = 0;
  bool _isSpinning = false;

  static const int _numSegments = 8;
  static const double _segmentAngle = 2 * pi / _numSegments;

  late List<SnowParticle> _snow;
  late List<CloudBlob> _clouds;
  final _rand = Random();
  double _screenW = 400, _screenH = 800;

  void _initParticles() {
    _snow = List.generate(120, (_) => SnowParticle(_rand, _screenW, _screenH));
    _clouds = List.generate(9, (_) => CloudBlob(_rand, _screenW, _screenH));
  }

  void _tickEnv() {
    if (!mounted) return;
    setState(() {
      for (final p in _snow) {
        p.y += p.speed;
        p.x += p.drift;
        if (p.y > _screenH + 10) {
          p.y = -10;
          p.x = _rand.nextDouble() * _screenW;
        }
        if (p.x > _screenW + 10) p.x = -10;
        if (p.x < -10) p.x = _screenW + 10;
      }
      for (final c in _clouds) {
        c.x += c.speed;
        if (c.x - c.w / 2 > _screenW + 50) c.x = -c.w / 2 - 50;
      }
    });
  }

  void _spin() {
    if (_isSpinning) return;
    setState(() { _isSpinning = true; });
    final extraSpins = ((_rand.nextInt(6) + 5) * 2 * pi);
    final landingSegment = _rand.nextInt(_numSegments);
    final landingAngle = landingSegment * _segmentAngle;
    final totalRotation = extraSpins + landingAngle;

    _spinAnim = Tween<double>(begin: _currentAngle, end: _currentAngle + totalRotation)
        .animate(CurvedAnimation(parent: _spinCtrl, curve: Curves.easeOutCubic));
    _spinCtrl.duration = const Duration(milliseconds: 4800);
    _spinCtrl.reset();
    _spinCtrl.forward().then((_) {
      _currentAngle = (_currentAngle + totalRotation) % (2 * pi);
      final idx = (_numSegments - (_currentAngle / _segmentAngle).floor()) % _numSegments;
      setState(() { _isSpinning = false; });
      _showResult(kSegments[idx % _numSegments]);
    });
  }

  void _showResult(WheelSegment seg) {
    showDialog(context: context, barrierColor: Colors.black54,
        builder: (_) => _ResultDialog(segment: seg));
  }

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _spinAnim = Tween<double>(begin: 0, end: 0).animate(_spinCtrl);
    _envCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 16))
      ..addListener(_tickEnv)
      ..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;
      _screenW = size.width;
      _screenH = size.height;
      _initParticles();
    });
    _snow = [];
    _clouds = [];
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _envCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _screenW = size.width;
    _screenH = size.height;
    if (_snow.isEmpty) _initParticles();

    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        // 1. Deep arctic gradient
        _ArcticGradient(),
        // 2. Aurora borealis shimmer
        _AuroraPainter(),
        // 3. Ice terrain at bottom
        CustomPaint(painter: _IceTerrainPainter(), size: size),
        // 4. Animated clouds
        CustomPaint(painter: _CloudPainter(clouds: _clouds), size: size),
        // 5. Snowfall
        CustomPaint(painter: _SnowPainter(particles: _snow), size: size),
        // 6. Frosted glass vignette edges
        _FrostVignette(),
        // 7. HUD
        SafeArea(child: Column(children: [
          _TopHud(),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Color(0xFFFFFFFF), Color(0xFFB3E5FC), Color(0xFFFFD700)],
                  ).createShader(r),
                  child: const Text('LUCKY WHEEL',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900,
                          letterSpacing: 3, color: Colors.white)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A3A50).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.lightBlue.shade200.withOpacity(0.4)),
                  ),
                  child: const Text('?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 4),
              Text('TRY YOUR LUCK — SPIN AND WIN BIG EVERY DAY',
                style: TextStyle(color: Colors.lightBlue.shade100.withOpacity(0.85),
                    fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.w600)),
            ]),
          ),
        ])),
        // 8. Wheel + button centred
        Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const SizedBox(height: 90),
          _WheelWithPointer(spinAnimation: _spinAnim),
          const SizedBox(height: 28),
          _SpinButton(onTap: _spin, isSpinning: _isSpinning),
          const SizedBox(height: 20),
        ])),
        // 9. Player badge
        Positioned(bottom: 20, left: 20, child: _PlayerBadge()),
      ]),
    );
  }
}

// ─── Background Layers ────────────────────────────────────────────────────────

class _ArcticGradient extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF020E1A), // near-black top
            Color(0xFF041E33),
            Color(0xFF072E50),
            Color(0xFF0D4A78),
            Color(0xFF1A6EA8),
            Color(0xFF3B9AC4),
            Color(0xFF7AC8E0),
          ],
          stops: [0.0, 0.12, 0.25, 0.40, 0.60, 0.80, 1.0],
        ),
      ),
    );
  }
}

class _AuroraPainter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 1,
      child: CustomPaint(painter: _AuroraCustomPainter()),
    );
  }
}

class _AuroraCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Aurora band 1 – teal/green
    final p1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFF00BFA5).withOpacity(0.22),
          const Color(0xFF00E5FF).withOpacity(0.14),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.5))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    final path1 = Path()
      ..moveTo(0, size.height * 0.08)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.02,
          size.width * 0.75, size.height * 0.12)
      ..quadraticBezierTo(size.width, size.height * 0.18, size.width, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.30)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.18, 0, size.height * 0.26)
      ..close();
    canvas.drawPath(path1, p1);

    // Aurora band 2 – purple/indigo
    final p2 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Colors.transparent,
          const Color(0xFF7C4DFF).withOpacity(0.16),
          const Color(0xFF00B0FF).withOpacity(0.10),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.45))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
    final path2 = Path()
      ..moveTo(size.width, size.height * 0.04)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.14,
          size.width * 0.2, size.height * 0.08)
      ..quadraticBezierTo(0, size.height * 0.04, 0, size.height * 0.15)
      ..lineTo(0, size.height * 0.25)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.20,
          size.width, size.height * 0.24)
      ..close();
    canvas.drawPath(path2, p2);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _IceTerrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Far glacier silhouette
    final far = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF1A5070).withOpacity(0.55), const Color(0xFF0D3048).withOpacity(0.9)],
      ).createShader(Rect.fromLTWH(0, size.height * 0.50, size.width, size.height * 0.5));
    final pathFar = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.08, size.height * 0.52)
      ..lineTo(size.width * 0.15, size.height * 0.60)
      ..lineTo(size.width * 0.28, size.height * 0.44)
      ..lineTo(size.width * 0.38, size.height * 0.56)
      ..lineTo(size.width * 0.50, size.height * 0.40)
      ..lineTo(size.width * 0.62, size.height * 0.54)
      ..lineTo(size.width * 0.76, size.height * 0.38)
      ..lineTo(size.width * 0.88, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.45)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(pathFar, far);

    // Near ice shelf
    final near = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFFB3E5FC).withOpacity(0.35), const Color(0xFF0288D1).withOpacity(0.7)],
      ).createShader(Rect.fromLTWH(0, size.height * 0.80, size.width, size.height * 0.2));
    final pathNear = Path()
      ..moveTo(0, size.height * 0.88)
      ..lineTo(size.width * 0.12, size.height * 0.82)
      ..lineTo(size.width * 0.22, size.height * 0.86)
      ..lineTo(size.width * 0.35, size.height * 0.79)
      ..lineTo(size.width * 0.50, size.height * 0.84)
      ..lineTo(size.width * 0.65, size.height * 0.78)
      ..lineTo(size.width * 0.80, size.height * 0.83)
      ..lineTo(size.width * 0.92, size.height * 0.80)
      ..lineTo(size.width, size.height * 0.85)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(pathNear, near);

    // Ice shards / crystal spikes along near terrain
    final shardPaint = Paint()
      ..color = const Color(0xFFE1F5FE).withOpacity(0.55)
      ..style = PaintingStyle.fill;
    final shardPositions = [0.12, 0.22, 0.35, 0.50, 0.65, 0.80, 0.92];
    for (final xFrac in shardPositions) {
      final bx = size.width * xFrac;
      final by = size.height * 0.83;
      final h2 = 18.0 + (xFrac * 17).toInt();
      final shard = Path()
        ..moveTo(bx - 6, by)
        ..lineTo(bx, by - h2)
        ..lineTo(bx + 6, by)
        ..close();
      canvas.drawPath(shard, shardPaint);
      // inner gloss on shard
      final glossShard = Paint()..color = Colors.white.withOpacity(0.4);
      final gs = Path()
        ..moveTo(bx - 2, by - 4)
        ..lineTo(bx, by - h2 + 4)
        ..lineTo(bx + 2, by - 4)
        ..close();
      canvas.drawPath(gs, glossShard);
    }

    // Frost ground gloss
    final frostPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withOpacity(0.18), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, size.height * 0.86, size.width, 24));
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.86, size.width, 24), frostPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CloudPainter extends CustomPainter {
  final List<CloudBlob> clouds;
  _CloudPainter({required this.clouds});

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in clouds) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(c.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
      // Draw fluffy ellipses stacked to form cloud
      canvas.drawOval(Rect.fromCenter(center: Offset(c.x, c.y), width: c.w, height: c.h), paint);
      canvas.drawOval(Rect.fromCenter(center: Offset(c.x - c.w * 0.22, c.y + c.h * 0.1), width: c.w * 0.65, height: c.h * 0.75), paint);
      canvas.drawOval(Rect.fromCenter(center: Offset(c.x + c.w * 0.22, c.y + c.h * 0.08), width: c.w * 0.6, height: c.h * 0.70), paint);
      // Extra light core
      final core = Paint()..color = Colors.white.withOpacity(c.opacity * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawOval(Rect.fromCenter(center: Offset(c.x, c.y - c.h * 0.05), width: c.w * 0.5, height: c.h * 0.5), core);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => true;
}

class _SnowPainter extends CustomPainter {
  final List<SnowParticle> particles;
  _SnowPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(p.opacity)
        ..maskFilter = p.radius > 2.5 ? const MaskFilter.blur(BlurStyle.normal, 1.5) : null;
      canvas.drawCircle(Offset(p.x, p.y), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter old) => true;
}

class _FrostVignette extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _FrostVignettePainter());
  }
}

class _FrostVignettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Corner frost crystalline overlay
    final corners = [
      Offset(0, 0), Offset(size.width, 0),
      Offset(0, size.height), Offset(size.width, size.height),
    ];
    for (final c in corners) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE1F5FE).withOpacity(0.22),
            Colors.transparent,
          ],
          radius: 0.8,
        ).createShader(Rect.fromCenter(center: c, width: 280, height: 280))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawRect(Rect.fromCenter(center: c, width: 280, height: 280), paint);
    }
    // Left/right edge ice fog
    final leftFog = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [const Color(0xFFB3E5FC).withOpacity(0.18), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, 80, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, 80, size.height), leftFog);
    final rightFog = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [const Color(0xFFB3E5FC).withOpacity(0.18), Colors.transparent],
      ).createShader(Rect.fromLTWH(size.width - 80, 0, 80, size.height));
    canvas.drawRect(Rect.fromLTWH(size.width - 80, 0, 80, size.height), rightFog);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Wheel With Pointer ───────────────────────────────────────────────────────

class _WheelWithPointer extends StatelessWidget {
  final Animation<double> spinAnimation;
  const _WheelWithPointer({required this.spinAnimation});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.82;
    return SizedBox(
      width: size,
      height: size + 44,
      child: Stack(alignment: Alignment.center, children: [
        // Outer frost glow halo
        Positioned(
          top: 22,
          child: Container(
            width: size + 28,
            height: size + 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.30), blurRadius: 40, spreadRadius: 10),
                BoxShadow(color: const Color(0xFF80DEEA).withOpacity(0.18), blurRadius: 80, spreadRadius: 20),
              ],
            ),
          ),
        ),
        // Pointer
        Positioned(top: 0, child: _GoldenPointer()),
        // Spinning wheel
        Positioned(
          top: 26,
          child: AnimatedBuilder(
            animation: spinAnimation,
            builder: (_, __) => Transform.rotate(
              angle: spinAnimation.value,
              child: _WheelBody(size: size),
            ),
          ),
        ),
      ]),
    );
  }
}

class _GoldenPointer extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(52, 50), painter: _PointerPainter());
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Shadow
    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final spath = Path()
      ..moveTo(size.width / 2, size.height + 4)
      ..lineTo(2, 2)
      ..lineTo(size.width - 2, 2)
      ..close();
    canvas.drawPath(spath, shadow);
    // Main arrow
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFFFFF9C4), const Color(0xFFFFD700), const Color(0xFFFF8F00), const Color(0xFFE65100)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
    // Gloss
    final gloss = Paint()..color = Colors.white.withOpacity(0.45)..strokeWidth = 1.5..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.32, 5), Offset(size.width * 0.48, size.height * 0.68), gloss);
    // Top edge highlight
    final edgePaint = Paint()..color = const Color(0xFFFFF9C4)..strokeWidth = 1.5..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), edgePaint);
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
        child: Stack(alignment: Alignment.center, children: [
          // Segment icons + labels
          ...List.generate(kSegments.length, (i) {
            final angle = i * (2 * pi / kSegments.length) - pi / 2 + (pi / kSegments.length);
            final r = size * 0.30;
            final x = size / 2 + r * cos(angle) - 20;
            final y = size / 2 + r * sin(angle) - 20;
            return Positioned(
              left: x, top: y,
              child: Transform.rotate(
                angle: angle + pi / 2,
                child: SizedBox(width: 40, height: 40,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(kSegments[i].icon, color: kSegments[i].iconColor, size: 17,
                        shadows: [Shadow(color: kSegments[i].iconColor.withOpacity(0.8), blurRadius: 8)]),
                    const SizedBox(height: 1),
                    Text(kSegments[i].label,
                      style: TextStyle(color: Colors.white, fontSize: 10,
                          fontWeight: FontWeight.w900, letterSpacing: 0.5,
                          shadows: [Shadow(color: Colors.black54, blurRadius: 3, offset: const Offset(0, 1))]),
                    ),
                  ]),
                ),
              ),
            );
          }),
          _CenterHub(size: size * 0.22),
        ]),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const n = 8;
    const sweep = 2 * pi / n;

    // Outer soft glow
    canvas.drawCircle(center, radius + 4,
        Paint()..color = const Color(0xFF00E5FF).withOpacity(0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));

    // Outer steel + ice rim
    canvas.drawCircle(center, radius,
        Paint()..shader = RadialGradient(colors: [
          const Color(0xFFB0BEC5), const Color(0xFF546E7A), const Color(0xFF1C3A50),
        ]).createShader(Rect.fromCircle(center: center, radius: radius)));

    // Ice texture rim (frosty ring)
    canvas.drawCircle(center, radius - 6,
        Paint()..color = const Color(0xFFE1F5FE).withOpacity(0.12)
          ..style = PaintingStyle.stroke..strokeWidth = 14
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));

    // Draw segments
    for (int i = 0; i < n; i++) {
      final startAngle = i * sweep - pi / 2;
      final seg = kSegments[i];
      final segPaint = Paint()
        ..shader = RadialGradient(
          colors: [seg.color, seg.darkColor],
          center: Alignment.center,
          radius: 1.2,
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.84));
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius * 0.84),
          startAngle, sweep, true, segPaint);

      // Segment inner frost highlight
      final frostPaint = Paint()
        ..color = const Color(0xFFE1F5FE).withOpacity(0.08)
        ..style = PaintingStyle.stroke..strokeWidth = 8;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius * 0.68),
          startAngle + 0.05, sweep - 0.10, false, frostPaint);

      // Divider
      canvas.drawLine(center,
          center + Offset(cos(startAngle) * radius * 0.84, sin(startAngle) * radius * 0.84),
          Paint()..color = const Color(0xFF90A4AE).withOpacity(0.7)..strokeWidth = 1.5);
    }

    // Icicle spikes around the outer rim
    final iciclePaint = Paint()..color = const Color(0xFFB3E5FC).withOpacity(0.75);
    final icicleGloss = Paint()..color = Colors.white.withOpacity(0.55);
    for (int i = 0; i < 16; i++) {
      final a = i * (2 * pi / 16);
      final tipR = radius - 2;
      final baseR = radius * 0.90;
      final spread = 0.08;
      final tip = center + Offset(cos(a) * tipR, sin(a) * tipR);
      final base1 = center + Offset(cos(a - spread) * baseR, sin(a - spread) * baseR);
      final base2 = center + Offset(cos(a + spread) * baseR, sin(a + spread) * baseR);
      final icicle = Path()..moveTo(tip.dx, tip.dy)..lineTo(base1.dx, base1.dy)..lineTo(base2.dx, base2.dy)..close();
      canvas.drawPath(icicle, iciclePaint);
      // gloss line on icicle
      canvas.drawLine(
        center + Offset(cos(a - spread * 0.3) * (baseR + 2), sin(a - spread * 0.3) * (baseR + 2)),
        center + Offset(cos(a - spread * 0.1) * (tipR - 4), sin(a - spread * 0.1) * (tipR - 4)),
        Paint()..color = Colors.white.withOpacity(0.45)..strokeWidth = 0.8,
      );
    }

    // Hanging icicle drips (longer, more dramatic at bottom half)
    final dripPaint = Paint()..color = const Color(0xFF80DEEA).withOpacity(0.60);
    final dripPositions = [0.3, 0.5, 0.7, 0.9, 1.1, 1.3, 1.5, 1.7, 1.9, 2.1, 2.3, 2.5, 2.7, 2.9];
    final r2 = Random(77);
    for (final frac in dripPositions) {
      final a = frac * pi; // bottom half
      final dripLen = 14.0 + r2.nextDouble() * 16;
      final bx = center.dx + (radius + 2) * cos(a);
      final by = center.dy + (radius + 2) * sin(a);
      final tx = center.dx + (radius + 2 + dripLen) * cos(a);
      final ty = center.dy + (radius + 2 + dripLen) * sin(a);
      final drip = Path()
        ..moveTo(bx - 3.5 * sin(a), by + 3.5 * cos(a))
        ..lineTo(tx, ty)
        ..lineTo(bx + 3.5 * sin(a), by - 3.5 * cos(a))
        ..close();
      canvas.drawPath(drip, dripPaint);
      // droplet at tip
      canvas.drawCircle(Offset(tx, ty), 3.5, Paint()..color = const Color(0xFFB2EBF2).withOpacity(0.8));
    }

    // Bolt decorations
    for (int i = 0; i < 16; i++) {
      final a = i * (2 * pi / 16) + pi / 16;
      final bx = center.dx + (radius - 12) * cos(a);
      final by = center.dy + (radius - 12) * sin(a);
      canvas.drawCircle(Offset(bx, by), 3, Paint()..color = const Color(0xFF78909C));
      canvas.drawCircle(Offset(bx - 0.8, by - 0.8), 1.2, Paint()..color = Colors.white.withOpacity(0.4));
    }

    // Inner separator ring with ice sheen
    canvas.drawCircle(center, radius * 0.45,
        Paint()..color = const Color(0xFF4FC3F7).withOpacity(0.35)..style = PaintingStyle.stroke..strokeWidth = 2.5);
    canvas.drawCircle(center, radius * 0.45,
        Paint()..color = Colors.white.withOpacity(0.10)..style = PaintingStyle.stroke..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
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
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFECEFF1), Color(0xFF90A4AE), Color(0xFF37474F)],
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 18, spreadRadius: 2),
          BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.25), blurRadius: 14, spreadRadius: -2),
          BoxShadow(color: Colors.white.withOpacity(0.12), blurRadius: 8, spreadRadius: -2, offset: const Offset(-3, -3)),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.48, height: size * 0.48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [Color(0xFFFFFFFF), Color(0xFFB0BEC5)]),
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

class _SpinButtonState extends State<_SpinButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.97, end: 1.03).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(scale: widget.isSpinning ? 1.0 : _scale.value, child: child),
      child: GestureDetector(
        onTap: widget.isSpinning ? null : widget.onTap,
        child: Container(
          width: 240, height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: widget.isSpinning
                ? const LinearGradient(colors: [Color(0xFF37474F), Color(0xFF263238)])
                : const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xFF69F0AE), Color(0xFF4CAF50), Color(0xFF2E7D32)]),
            boxShadow: widget.isSpinning ? [] : [
              BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.55), blurRadius: 24, offset: const Offset(0, 6)),
              BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.20), blurRadius: 16, spreadRadius: 2),
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3)),
            ],
            border: Border.all(
              color: widget.isSpinning ? Colors.transparent : const Color(0xFFA5D6A7),
              width: 1.5,
            ),
          ),
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
              top: 0, left: 20, right: 20,
              child: Container(
                height: 26,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.white.withOpacity(0.22), Colors.transparent],
                  ),
                ),
              ),
            ),
            Text(widget.isSpinning ? 'SPINNING...' : 'BASIC SPIN',
              style: const TextStyle(color: Colors.white, fontSize: 20,
                  fontWeight: FontWeight.w900, letterSpacing: 3,
                  shadows: [Shadow(color: Colors.black38, offset: Offset(0, 2), blurRadius: 4)])),
          ]),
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
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.lightBlue.withOpacity(0.25)),
            boxShadow: [BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.15), blurRadius: 10)],
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
        ),
        const Spacer(),
        _ResourceChip(icon: Icons.local_fire_department_rounded, value: '15', color: const Color(0xFFFF6F00)),
        const SizedBox(width: 6),
        _ResourceChip(icon: Icons.radio_button_checked, value: '6.6K', color: const Color(0xFF80DEEA)),
        const SizedBox(width: 6),
        _ResourceChip(icon: Icons.construction_rounded, value: '28.6K', color: const Color(0xFFFF8F00)),
        const SizedBox(width: 6),
        _ResourceChip(icon: Icons.fast_forward_rounded, value: '0', color: const Color(0xFF4FC3F7)),
        const SizedBox(width: 8),
        const Icon(Icons.settings_rounded, color: Colors.white70, size: 26),
      ]),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  final IconData icon; final String value; final Color color;
  const _ResourceChip({required this.icon, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.40),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.30)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.12), blurRadius: 6)],
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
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
        color: Colors.black.withOpacity(0.50),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD32F2F), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFFD32F2F).withOpacity(0.25), blurRadius: 12)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: const [
        Text('GATOR TRAITOR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 13)),
        SizedBox(height: 2),
        Text('GATO', style: TextStyle(color: Color(0xFFEF9A9A), fontSize: 11, letterSpacing: 1.5)),
      ]),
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
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF0D2233), Color(0xFF041625)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.28), blurRadius: 40, spreadRadius: 6),
            BoxShadow(color: const Color(0xFFFFD700).withOpacity(0.12), blurRadius: 20),
          ],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              colors: [Color(0xFFFFFFFF), Color(0xFFB3E5FC), Color(0xFFFFD700)],
            ).createShader(r),
            child: const Text('YOU WON!',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 3, color: Colors.white)),
          ),
          const SizedBox(height: 20),
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: segment.color.withOpacity(0.2),
              border: Border.all(color: segment.iconColor, width: 2),
              boxShadow: [BoxShadow(color: segment.iconColor.withOpacity(0.45), blurRadius: 20)],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(segment.icon, color: segment.iconColor, size: 36,
                  shadows: [Shadow(color: segment.iconColor.withOpacity(0.9), blurRadius: 12)]),
              Text(segment.label,
                  style: TextStyle(color: segment.iconColor, fontWeight: FontWeight.w900, fontSize: 20)),
            ]),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF69F0AE), Color(0xFF2E7D32)]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.5), blurRadius: 18, offset: const Offset(0, 4))],
              ),
              child: const Text('CLAIM REWARD',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }
}