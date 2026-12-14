import 'dart:math' as math;
import 'package:flutter/material.dart';

class BotanicalBackground extends StatefulWidget {
  final Widget child;

  const BotanicalBackground({
    super.key,
    required this.child,
  });

  @override
  State<BotanicalBackground> createState() =>
      _BotanicalBackgroundState();
}

class _BotanicalBackgroundState
    extends State<BotanicalBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        // 1. Premium Base Gradient (Deep Forest/Emerald or Light Sage)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xFF021B13),
                        Color(0xFF04281D),
                        Color(0xFF063527),
                      ]
                    : const [
                        Color(0xFFE9EFEC), // Soft Sage
                        Color(0xFFDEE9E2), // Mid Sage
                        Color(0xFFF5F7E8), // Creamy Leaf
                      ],
              ),
            ),
          ),
        ),

        // 2. Animated Botanical "Aura"
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: ArtisticBotanicalPainter(
                  animation: _controller.value,
                  isDark: isDark,
                ),
              );
            },
          ),
        ),

        // 3. Subtle Vignette for content focus
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.5,
                colors: [
                  Colors.transparent,
                  isDark
                      ? Colors.black.withOpacity(0.4)
                      : const Color(0xFF1B3D26).withOpacity(0.1),
                ],
              ),
            ),
          ),
        ),

        // 4. The actual content
        Positioned.fill(
          child: widget.child,
        ),
      ],
    );
  }
}

class ArtisticBotanicalPainter extends CustomPainter {
  final double animation;
  final bool isDark;

  ArtisticBotanicalPainter({required this.animation, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation * 2 * math.pi;

    // Draw large, soft botanical "glows" in the background
    _drawBotanicalAura(canvas, size, t);

    // Draw stylized, elegant wheat stalks
    _drawStylizedWheat(
      canvas,
      size,
      t,
      count: 12,
      opacity: isDark ? 0.1 : 0.2,
      swaySpeed: 0.2,
      heightMultiplier: 0.18, // Reduced to keep background below central text
      color: isDark ? const Color(0xFF95D5B2) : const Color(0xFF1B3D26),
      isForeground: false,
    );

    _drawStylizedWheat(
      canvas,
      size,
      t + 1.5,
      count: 7,
      opacity: isDark ? 0.05 : 0.1,
      swaySpeed: 0.35,
      heightMultiplier: 0.25, // Reduced to keep background below central text
      color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF7A6115),
      isForeground: true,
    );

    // Ambient floating light motes
    _drawLightMotes(canvas, size, t);
  }

  void _drawBotanicalAura(Canvas canvas, Size size, double t) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    for (int i = 0; i < 3; i++) {
      final x = (size.width / 2) + math.sin(t * 0.1 + i) * (size.width * 0.3);
      final y = size.height * 0.8 + math.cos(t * 0.15 + i) * 100;
      
      paint.color = isDark 
          ? const Color(0xFF1B4332).withOpacity(0.2)
          : const Color(0xFFA3B18A).withOpacity(0.3);
      canvas.drawCircle(Offset(x, y), 200, paint);
    }
  }

  void _drawStylizedWheat(
    Canvas canvas,
    Size size,
    double t, {
    required int count,
    required double opacity,
    required double swaySpeed,
    required double heightMultiplier,
    required Color color,
    required bool isForeground,
  }) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isForeground ? 1.5 : 1.0
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isForeground ? 0 : 2);

    for (int i = 0; i < count; i++) {
      final xBase = (size.width / (count + 1)) * (i + 1);
      final height = (size.height * heightMultiplier) + (math.sin(i * 1.5) * 40);
      final sway = math.sin(t * swaySpeed + i) * (isForeground ? 40 : 20);

      final p1 = Offset(xBase, size.height + 20);
      final p2 = Offset(xBase + sway, size.height - height);
      final cp = Offset(xBase + (sway * 0.3), size.height - (height * 0.6));

      // Draw elegant curved stalk
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(cp.dx, cp.dy, p2.dx, p2.dy);
      canvas.drawPath(path, paint);

      // Draw abstract wheat head
      _drawAestheticHead(canvas, p2, sway, color.withOpacity(opacity * 2), isForeground);
    }
  }

  void _drawAestheticHead(Canvas canvas, Offset top, double sway, Color color, bool isForeground) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final int kernelPairs = 4;
    final double spacing = 10.0;
    
    // Draw a subtle central rachis
    final rachisPaint = Paint()
      ..color = color.withOpacity(color.opacity * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isForeground ? 1.2 : 0.8;
      
    final headHeight = (kernelPairs * spacing) + 15;
    final headTop = Offset(top.dx + (sway * 0.1), top.dy - headHeight);
    
    canvas.drawLine(top, headTop, rachisPaint);

    for (int i = 0; i < kernelPairs + 1; i++) {
      if (i == 0) {
        canvas.save();
        canvas.translate(headTop.dx, headTop.dy);
        canvas.rotate(sway * 0.005);
        _drawWheatKernel(canvas, paint, isForeground ? 6 : 5, 12);
        canvas.restore();
      } else {
        final progress = (i - 1) / kernelPairs;
        final y = headTop.dy + 12 + ((i - 1) * spacing);
        final centerX = headTop.dx + (top.dx - headTop.dx) * (progress);

        for (int side in [-1, 1]) {
          canvas.save();
          final x = centerX + (side * (3 + (1 - progress) * 2));
          canvas.translate(x, y);
          canvas.rotate((side * 0.7) + (sway * 0.005));
          _drawWheatKernel(canvas, paint, isForeground ? 5.5 : 4.5, 14);
          canvas.restore();
        }
      }
    }
  }

  void _drawWheatKernel(Canvas canvas, Paint paint, double width, double height) {
    final path = Path()
      ..moveTo(0, -height / 2)
      ..quadraticBezierTo(width / 2, 0, 0, height / 2)
      ..quadraticBezierTo(-width / 2, 0, 0, -height / 2)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawLightMotes(Canvas canvas, Size size, double t) {
    final paint = Paint();
    for (int i = 0; i < 15; i++) {
      final x = (i * 257.7 % size.width) + math.sin(t * 0.2 + i) * 30;
      final y = (size.height - (t * 15 + i * 60) % size.height);
      
      final opacity = isDark 
          ? 0.02 + (math.sin(t * 0.5 + i) * 0.01)
          : 0.1 + (math.sin(t * 0.5 + i) * 0.05);
          
      paint.color = isDark 
          ? Colors.white.withOpacity(opacity.clamp(0, 1))
          : const Color(0xFF1B3D26).withOpacity(opacity.clamp(0, 1));
      
      canvas.drawCircle(
        Offset(x, y), 
        1.5 + (i % 2), 
        paint..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
      );
    }
  }

  @override
  bool shouldRepaint(covariant ArtisticBotanicalPainter oldDelegate) => 
      oldDelegate.animation != animation || oldDelegate.isDark != isDark;
}
