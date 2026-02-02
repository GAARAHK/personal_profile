import 'dart:math';
import 'package:flutter/material.dart';

enum ParticleType {
  snow,
  petal,
}

class ParticleOverlay extends StatefulWidget {
  final ParticleType type;
  final int numberOfParticles;

  const ParticleOverlay({
    super.key,
    this.type = ParticleType.petal,
    this.numberOfParticles = 30,
  });

  @override
  State<ParticleOverlay> createState() => _ParticleOverlayState();
}

class _ParticleOverlayState extends State<ParticleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Infinite duration effectively
    )..repeat();
    
    // Initialize particles later when we have size, or just random 0..1 coordinates
    _particles = List.generate(widget.numberOfParticles, (index) => _generateParticle());
  }

  _Particle _generateParticle() {
    return _Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      speed: _random.nextDouble() * 0.5 + 0.2, // 0.2 to 0.7
      size: _random.nextDouble() * 5 + 3, // 3 to 8
      rotation: _random.nextDouble() * pi * 2,
      rotationSpeed: (_random.nextDouble() - 0.5) * 0.1,
      opacity: _random.nextDouble() * 0.5 + 0.3,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            type: widget.type,
            controllerValue: _controller.value, // Just to trigger repaint
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x; // 0.0 to 1.0
  double y; // 0.0 to 1.0
  double speed;
  double size;
  double rotation;
  double rotationSpeed;
  double opacity;

  _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.opacity,
  });

  void update() {
    y += speed * 0.005;
    x += sin(y * 10) * 0.002; // Meander
    rotation += rotationSpeed;

    if (y > 1.0) {
      y = -0.1;
      x = Random().nextDouble();
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final ParticleType type;
  final double controllerValue;

  _ParticlePainter({
    required this.particles,
    required this.type,
    required this.controllerValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (var particle in particles) {
      particle.update();

      double dx = particle.x * size.width;
      double dy = particle.y * size.height;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(particle.rotation);

      if (type == ParticleType.snow) {
        paint.color = Colors.white.withValues(alpha: particle.opacity);
        canvas.drawCircle(Offset.zero, particle.size / 2, paint);
      } else {
        // Petal (Peach blossom pink)
        paint.color = const Color(0xFFFFCDD2).withValues(alpha: particle.opacity);
        // Simple oval petal shape
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: particle.size, height: particle.size * 1.5),
          paint,
        );
      }
      
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
