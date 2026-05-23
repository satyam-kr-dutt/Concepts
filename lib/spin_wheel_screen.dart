import 'dart:math';
import 'package:flutter/material.dart';

class PremiumSpinWheelScreen extends StatefulWidget {
  const PremiumSpinWheelScreen({super.key});

  @override
  State<PremiumSpinWheelScreen> createState() => _PremiumSpinWheelScreenState();
}

class _PremiumSpinWheelScreenState extends State<PremiumSpinWheelScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  double _currentRotation = 0;
  bool _isSpinning = false;
  String? _lastWinner;

  final Color primaryBlue = const Color(0xFF0B4DA1);
  final Color secondaryBlue = const Color(0xFF2A72D2);
  final Color goldColor = const Color(0xFFFFD54F);

  final List<WheelItem> items = [
    WheelItem("₹500", Icons.wallet_giftcard, const Color(0xFF0B4DA1)),
    WheelItem("10% OFF", Icons.local_offer, Colors.white),
    WheelItem("₹1000", Icons.currency_rupee, const Color(0xFF0B4DA1)),
    WheelItem("CASHBACK", Icons.account_balance_wallet, Colors.white),
    WheelItem("TRY AGAIN", Icons.refresh, const Color(0xFF0B4DA1)),
    WheelItem("FREE SPIN", Icons.casino, Colors.white),
    WheelItem("₹5000", Icons.payments, const Color(0xFF0B4DA1)),
    WheelItem("MEGA WIN", Icons.workspace_premium, Colors.white),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    _animation = const AlwaysStoppedAnimation(0);

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _blinkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _blinkController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  void spinWheel() {
    if (_isSpinning) return;

    setState(() => _isSpinning = true);

    final random = Random();

    final itemCount = items.length;
    final sweep = 2 * pi / itemCount;

    final selectedIndex = random.nextInt(itemCount);

    final segmentCenter = selectedIndex * sweep + sweep / 2;

    const pointerAngle = -pi / 2;

    double targetAngle = (pointerAngle - segmentCenter) % (2 * pi);

    if (targetAngle < 0) {
      targetAngle += 2 * pi;
    }

    final currentAngle = _currentRotation % (2 * pi);

    double delta = targetAngle - currentAngle;

    if (delta <= 0) {
      delta += 2 * pi;
    }

    final totalRotation = _currentRotation + delta + 6 * 2 * pi;

    _animation = Tween<double>(
      begin: _currentRotation,
      end: totalRotation,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart));

    _currentRotation = totalRotation;

    _controller.forward(from: 0).whenComplete(() {
      setState(() {
        _isSpinning = false;
        _lastWinner = items[selectedIndex].title;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000814),

      body: Stack(
        children: [
          /// BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                radius: 1.4,
                colors: [
                  Color(0xFF001A3A),
                  Color(0xFF001030),
                  Color(0xFF000814),
                ],
              ),
            ),
          ),

          Positioned(
            top: -120,
            left: -100,
            child: glowCircle(280, secondaryBlue.withOpacity(.35)),
          ),

          Positioned(
            bottom: -120,
            right: -100,
            child: glowCircle(280, primaryBlue.withOpacity(.25)),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

                /// TITLE
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),

                        border: Border.all(color: goldColor.withOpacity(.7)),

                        color: Colors.white.withOpacity(.04),
                      ),

                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.workspace_premium,
                            color: goldColor,
                            size: 30,
                          ),

                          const SizedBox(width: 10),

                          ShaderMask(
                            shaderCallback: (bounds) {
                              return LinearGradient(
                                colors: [
                                  Colors.white,
                                  secondaryBlue,
                                  goldColor,
                                ],
                              ).createShader(bounds);
                            },

                            child: const Text(
                              "SPIN & WIN",

                              style: TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Unlock Rewards • Cashback • Coupons",

                      style: TextStyle(
                        color: Colors.white.withOpacity(.7),
                        letterSpacing: 1,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 45),

                Expanded(
                  child: Stack(
                    alignment: Alignment.center,

                    children: [
                      glowCircle(430, primaryBlue.withOpacity(.18)),

                      /// OUTER RING
                      Container(
                        width: 390,
                        height: 390,

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          border: Border.all(color: goldColor, width: 5),

                          boxShadow: [
                            BoxShadow(
                              color: goldColor.withOpacity(.4),
                              blurRadius: 40,
                            ),
                          ],
                        ),
                      ),

                      /// LED LIGHTS
                      AnimatedBuilder(
                        animation: _blinkAnimation,

                        builder: (_, __) {
                          return SizedBox(
                            width: 390,
                            height: 390,

                            child: CustomPaint(
                              painter: LEDRingPainter(
                                ledColor: goldColor,
                                brightness: _blinkAnimation.value,
                              ),
                            ),
                          );
                        },
                      ),

                      /// PREMIUM POINTER
                      Positioned(
                        top: -5,

                        child: CustomPaint(
                          size: const Size(40, 75),

                          painter: PremiumPointerPainter(
                            goldColor: goldColor,
                            secondaryBlue: secondaryBlue,
                          ),
                        ),
                      ),

                      /// SPINNING WHEEL
                      AnimatedBuilder(
                        animation: _animation,

                        builder: (_, child) {
                          return Transform.rotate(
                            angle: _animation.value,
                            child: child,
                          );
                        },

                        child: Container(
                          width: 320,
                          height: 320,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            border: Border.all(
                              color: goldColor.withOpacity(.8),
                              width: 2,
                            ),
                          ),

                          child: CustomPaint(
                            painter: PremiumWheelPainter(items),
                          ),
                        ),
                      ),

                      /// CENTER BUTTON
                      GestureDetector(
                        onTap: spinWheel,

                        child: Container(
                          width: 120,
                          height: 120,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            gradient: const RadialGradient(
                              colors: [
                                Color(0xFF0B4DA1),
                                Color(0xFF2A72D2),
                                Color(0xFF0A3F84),
                              ],
                            ),

                            border: Border.all(color: goldColor, width: 5),

                            boxShadow: [
                              BoxShadow(
                                color: goldColor.withOpacity(.6),
                                blurRadius: 35,
                              ),
                            ],
                          ),

                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: [
                              Text(
                                _isSpinning ? "..." : "SPIN",

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                _isSpinning ? "Spinning" : "Tap To Play",

                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_lastWinner != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),

                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),

                      gradient: LinearGradient(
                        colors: [primaryBlue, secondaryBlue],
                      ),

                      border: Border.all(color: goldColor.withOpacity(.6)),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(Icons.emoji_events, color: goldColor),

                        const SizedBox(width: 10),

                        Text(
                          "You won: $_lastWinner!",

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        boxShadow: [BoxShadow(color: color, blurRadius: 120, spreadRadius: 40)],
      ),
    );
  }
}

// ======================================================
// WHEEL PAINTER
// ======================================================

class PremiumWheelPainter extends CustomPainter {
  final List<WheelItem> items;

  PremiumWheelPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final rect = Rect.fromCircle(center: center, radius: size.width / 2);

    final sweep = 2 * pi / items.length;

    for (int i = 0; i < items.length; i++) {
      final item = items[i];

      canvas.drawArc(
        rect,
        i * sweep,
        sweep,
        true,

        Paint()
          ..shader = LinearGradient(
            colors: [item.color.withOpacity(.95), item.color],
          ).createShader(rect),
      );

      canvas.drawArc(
        rect,
        i * sweep,
        sweep,
        true,

        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFFFFD700).withOpacity(.75),
      );

      final angle = i * sweep + sweep / 2;

      final radius = size.width / 3;

      final textColor = item.color.computeLuminance() > 0.5
          ? Colors.black
          : Colors.white;

      final itemCenter = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );

      canvas.save();
      canvas.translate(itemCenter.dx, itemCenter.dy);
      canvas.rotate(angle + pi / 2);

      const iconSize = 26.0;
      final iconPainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(item.icon.codePoint),
          style: TextStyle(
            fontSize: iconSize,
            fontFamily: item.icon.fontFamily,
            package: item.icon.fontPackage,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      iconPainter.paint(
        canvas,
        Offset(-iconPainter.width / 2, -iconPainter.height - 8),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: item.title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 70);

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, 6),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// ======================================================
// LED RING
// ======================================================

class LEDRingPainter extends CustomPainter {
  final Color ledColor;
  final double brightness;

  LEDRingPainter({required this.ledColor, required this.brightness});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = size.width / 2 - 20;

    const totalLights = 16;

    for (int i = 0; i < totalLights; i++) {
      final angle = (2 * pi * i) / totalLights;

      final bulbCenter = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      final bool isLarge = i.isEven;
      final double glowAlpha = isLarge ? 0.12 + 0.22 * brightness : 0.06 + 0.16 * brightness;
      final double midAlpha = isLarge ? 0.18 + 0.30 * brightness : 0.10 + 0.20 * brightness;
      final double bodyAlpha = isLarge ? 0.30 + 0.58 * brightness : 0.16 + 0.48 * brightness;
      final double coreAlpha = isLarge ? 0.38 + 0.62 * brightness : 0.24 + 0.56 * brightness;
      final double bulbRadius = isLarge ? 10.5 : 6.5;

      canvas.drawCircle(
        bulbCenter,
        22,
        Paint()
          ..color = ledColor.withOpacity(glowAlpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
      );

      canvas.drawCircle(
        bulbCenter,
        14,
        Paint()
          ..color = const Color(0xFFDFF6FF).withOpacity(midAlpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );

      if (isLarge) {
        final diamondSide = bulbRadius * 1.4;
        final diamondPath = Path()
          ..moveTo(bulbCenter.dx, bulbCenter.dy - diamondSide / 2)
          ..lineTo(bulbCenter.dx + diamondSide / 2, bulbCenter.dy)
          ..lineTo(bulbCenter.dx, bulbCenter.dy + diamondSide / 2)
          ..lineTo(bulbCenter.dx - diamondSide / 2, bulbCenter.dy)
          ..close();

        canvas.drawPath(
          diamondPath,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, -0.2),
              radius: 0.8,
              colors: [
                Colors.white.withOpacity(coreAlpha),
                const Color(0xFFE8F7FF).withOpacity(bodyAlpha),
                const Color(0xFFBDE9FF).withOpacity(bodyAlpha * 0.8),
              ],
            ).createShader(Rect.fromCircle(center: bulbCenter, radius: diamondSide)),
        );
      } else {
        canvas.drawCircle(
          bulbCenter,
          bulbRadius,
          Paint()..color = Colors.white.withOpacity(bodyAlpha),
        );
      }

      canvas.drawCircle(
        bulbCenter,
        6,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withOpacity(coreAlpha),
              const Color(0xFFE8F7FF).withOpacity(coreAlpha),
              const Color(0xFFBDE9FF).withOpacity(coreAlpha),
            ],
          ).createShader(
            Rect.fromCircle(center: bulbCenter, radius: 8),
          ),
      );

      canvas.drawCircle(
        bulbCenter,
        2.5,
        Paint()..color = Colors.white.withOpacity(0.8 * brightness),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LEDRingPainter oldDelegate) {
    return oldDelegate.brightness != brightness;
  }
}

// ======================================================
// ULTRA PREMIUM POINTER
// ======================================================

class PremiumPointerPainter extends CustomPainter {
  final Color goldColor;
  final Color secondaryBlue;

  PremiumPointerPainter({required this.goldColor, required this.secondaryBlue});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    final bodyPath = Path();

    bodyPath.moveTo(centerX, size.height);

    bodyPath.quadraticBezierTo(
      size.width * .12,
      size.height * .60,
      0,
      size.height * .30,
    );

    bodyPath.lineTo(centerX, 0);

    bodyPath.lineTo(size.width, size.height * .30);

    bodyPath.quadraticBezierTo(
      size.width * .88,
      size.height * .60,
      centerX,
      size.height,
    );

    bodyPath.close();

    final goldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,

        colors: [
          const Color(0xFFFFF8E1),

          const Color(0xFFFFE082),

          const Color(0xFFFFC107),

          const Color(0xFFFFD54F),

          const Color(0xFFB8860B),

          const Color(0xFFFFF3B0),
        ],

        stops: const [0.0, 0.18, 0.38, 0.55, 0.82, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawShadow(bodyPath, Colors.black.withOpacity(.7), 20, true);

    canvas.drawPath(bodyPath, goldPaint);

    final reflectionPath = Path();

    reflectionPath.moveTo(centerX, size.height - 12);

    reflectionPath.lineTo(size.width * .26, size.height * .36);

    reflectionPath.lineTo(centerX, 14);

    reflectionPath.close();

    canvas.drawPath(
      reflectionPath,

      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,

          colors: [
            Colors.white.withOpacity(.85),
            Colors.white.withOpacity(.08),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      bodyPath,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xFF6D4C00),
    );

    canvas.drawPath(
      bodyPath,

      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFF3B0),
    );

    canvas.drawLine(
      Offset(centerX, 16),
      Offset(centerX, size.height - 18),

      Paint()
        ..strokeWidth = 2.2
        ..shader = LinearGradient(
          colors: [Colors.white, const Color(0xFFB8860B)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final emblemCenter = Offset(centerX, size.height * .48);

    canvas.drawCircle(
      emblemCenter,
      18,

      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF3B0),
            const Color(0xFFFFC107),
            const Color(0xFFB8860B),
          ],
        ).createShader(Rect.fromCircle(center: emblemCenter, radius: 18)),
    );

    canvas.drawCircle(
      emblemCenter,
      11,

      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            const Color(0xFFFFD54F),
            const Color(0xFFFFB300),
          ],
        ).createShader(Rect.fromCircle(center: emblemCenter, radius: 11)),
    );

    final capRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, -8), width: 28, height: 32),

      const Radius.circular(8),
    );

    canvas.drawRRect(
      capRect,

      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,

          colors: [
            Colors.white,
            const Color(0xFFFFD54F),
            const Color(0xFFB8860B),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawCircle(
      Offset(centerX, -8),
      4,

      Paint()..color = const Color(0xFF6D4C00),
    );

    final gemCenter = Offset(centerX, size.height + 4);

    canvas.drawCircle(
      gemCenter,
      7,

      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, Colors.grey.shade300, Colors.white70],
        ).createShader(Rect.fromCircle(center: gemCenter, radius: 7)),
    );

    canvas.drawCircle(
      Offset(gemCenter.dx - 2, gemCenter.dy - 2),

      1.5,

      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// ======================================================
// MODEL
// ======================================================

class WheelItem {
  final String title;
  final IconData icon;
  final Color color;

  WheelItem(this.title, this.icon, this.color);
}
