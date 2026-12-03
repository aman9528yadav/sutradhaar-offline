import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/sutradhaar_tokens.dart';
import '../models/nebula_particle_data.dart';

/// Full-bleed 3D WebGL-equivalent particle vortex & celestial orbital ring canvas.
class NebulaCanvasWidget extends StatelessWidget {
  final NebulaParticleData data;
  final double elapsedSeconds;
  final Offset tilt;

  const NebulaCanvasWidget({
    super.key,
    required this.data,
    required this.elapsedSeconds,
    required this.tilt,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _Nebula3DPainter(
          data: data,
          elapsed: elapsedSeconds,
          tilt: tilt,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _Nebula3DPainter extends CustomPainter {
  final NebulaParticleData data;
  final double elapsed;
  final Offset tilt;

  _Nebula3DPainter({
    required this.data,
    required this.elapsed,
    required this.tilt,
  });

  static const double _tanHalfFov = 0.4452286853;
  static const double _systemOffsetY = 0.62;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double coalesceT = (elapsed / 4.6).clamp(0.0, 1.0);
    final double eased = SutradhaarTokens.easeInOutCubic(coalesceT);
    final double cameraZ = 8.6 - eased * 3.5;

    final double focalLength = (size.height * 0.5) / _tanHalfFov;
    final double centerX = size.width * 0.5;
    final double centerY = size.height * 0.5;

    _paintStarfield(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      focalLength: focalLength,
      cameraZ: cameraZ,
    );

    _paintOrbitalRing(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      focalLength: focalLength,
      cameraZ: cameraZ,
      radius: 1.48,
      rotX: math.pi * 0.38 + tilt.dy * 0.52,
      rotY: tilt.dx * 0.42,
      rotZ: 0.0,
      scale: eased,
      color: SutradhaarTokens.amber300.withOpacity(0.42),
      strokeWidth: 1.45,
    );

    final double outerScale =
        SutradhaarTokens.easeOutExpo((elapsed / 4.8).clamp(0.0, 1.0));
    _paintOrbitalRing(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      focalLength: focalLength,
      cameraZ: cameraZ,
      radius: 1.86,
      rotX: math.pi * 0.42 + tilt.dy * 0.45,
      rotY: -0.22 + tilt.dx * 0.35,
      rotZ: elapsed * 0.08,
      scale: outerScale,
      color: SutradhaarTokens.particleCyan.withOpacity(0.24),
      strokeWidth: 0.95,
    );

    _paintNebulaParticles(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      focalLength: focalLength,
      cameraZ: cameraZ,
      eased: eased,
    );
  }

  void _paintStarfield({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double focalLength,
    required double cameraZ,
  }) {
    final double rotY = elapsed * 0.012 + tilt.dx * 0.12;
    final double rotX = tilt.dy * 0.12;

    final double cosY = math.cos(rotY);
    final double sinY = math.sin(rotY);
    final double cosX = math.cos(rotX);
    final double sinX = math.sin(rotX);

    final starPaint = Paint()
      ..color = SutradhaarTokens.starSlate.withOpacity(0.45)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final stars = data.starPositions;
    for (int i = 0; i < NebulaParticleData.starCount; i++) {
      final i3 = i * 3;
      final double x0 = stars[i3];
      final double y0 = stars[i3 + 1];
      final double z0 = stars[i3 + 2];

      final double x1 = x0 * cosY + z0 * sinY;
      final double z1 = -x0 * sinY + z0 * cosY;
      final double y2 = y0 * cosX - z1 * sinX;
      final double z2 = y0 * sinX + z1 * cosX;

      final double depth = cameraZ - z2;
      if (depth <= 0.1) continue;

      final double scale = focalLength / depth;
      final double sx = centerX + x1 * scale;
      final double sy = centerY - y2 * scale;
      final double radius = (0.013 * scale).clamp(0.55, 1.9);

      canvas.drawCircle(Offset(sx, sy), radius, starPaint);
    }
  }

  void _paintOrbitalRing({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double focalLength,
    required double cameraZ,
    required double radius,
    required double rotX,
    required double rotY,
    required double rotZ,
    required double scale,
    required Color color,
    required double strokeWidth,
  }) {
    if (scale <= 0.005) return;

    const int segments = 120;
    final path = Path();
    bool started = false;

    final double cosX = math.cos(rotX);
    final double sinX = math.sin(rotX);
    final double cosY = math.cos(rotY);
    final double sinY = math.sin(rotY);
    final double cosZ = math.cos(rotZ);
    final double sinZ = math.sin(rotZ);

    for (int i = 0; i <= segments; i++) {
      final double theta = (i / segments) * math.pi * 2.0;
      double x = math.cos(theta) * radius * scale;
      double y = math.sin(theta) * radius * scale;
      double z = 0.0;

      final double y1 = y * cosX - z * sinX;
      final double z1 = y * sinX + z * cosX;
      y = y1;
      z = z1;

      final double x2 = x * cosY + z * sinY;
      final double z2 = -x * sinY + z * cosY;
      x = x2;
      z = z2;

      final double x3 = x * cosZ - y * sinZ;
      final double y3 = x * sinZ + y * cosZ;
      x = x3;
      y = y3 + _systemOffsetY;

      final double depth = cameraZ - z;
      if (depth <= 0.1) continue;

      final double proj = focalLength / depth;
      final double sx = centerX + x * proj;
      final double sy = centerY - y * proj;

      if (!started) {
        path.moveTo(sx, sy);
        started = true;
      } else {
        path.lineTo(sx, sy);
      }
    }

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..blendMode = BlendMode.plus
      ..isAntiAlias = true;

    canvas.drawPath(path, ringPaint);
  }

  void _paintNebulaParticles({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double focalLength,
    required double cameraZ,
    required double eased,
  }) {
    final double swirlAngle = (1.0 - eased) * 4.8 + elapsed * 0.18;
    final double cosSwirl = math.cos(swirlAngle);
    final double sinSwirl = math.sin(swirlAngle);

    final double sysRotX = 0.24 + tilt.dy * 0.52;
    final double sysRotZ = tilt.dx * -0.42;
    final double cosRX = math.cos(sysRotX);
    final double sinRX = math.sin(sysRotX);
    final double cosRZ = math.cos(sysRotZ);
    final double sinRZ = math.sin(sysRotZ);

    final startPos = data.startPositions;
    final targetPos = data.targetPositions;
    final colors = data.particleColors;
    final double oneMinusEased = 1.0 - eased;

    final particlePaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.plus
      ..isAntiAlias = false;

    for (int i = 0; i < NebulaParticleData.particleCount; i++) {
      final int i3 = i * 3;

      final double ix = startPos[i3] * oneMinusEased + targetPos[i3] * eased;
      final double iy =
          startPos[i3 + 1] * oneMinusEased + targetPos[i3 + 1] * eased;
      final double iz =
          startPos[i3 + 2] * oneMinusEased + targetPos[i3 + 2] * eased;

      final double sx = ix * cosSwirl - iz * sinSwirl;
      final double sy =
          iy + math.sin(elapsed * 1.1 + i * 0.05) * 0.02 * eased;
      final double sz = ix * sinSwirl + iz * cosSwirl;

      final double y1 = sy * cosRX - sz * sinRX;
      final double z1 = sy * sinRX + sz * cosRX;
      final double x2 = sx * cosRZ - y1 * sinRZ;
      final double y2 = sx * sinRZ + y1 * cosRZ + _systemOffsetY;

      final double depth = cameraZ - z1;
      if (depth <= 0.15) continue;

      final double proj = focalLength / depth;
      final double screenX = centerX + x2 * proj;
      final double screenY = centerY - y2 * proj;

      final double radius = (0.024 * proj).clamp(0.75, 3.2);

      particlePaint.color = colors[i].withOpacity(0.94);
      canvas.drawCircle(Offset(screenX, screenY), radius, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _Nebula3DPainter oldDelegate) {
    return oldDelegate.elapsed != elapsed ||
        oldDelegate.tilt != tilt ||
        oldDelegate.data != data;
  }
}
