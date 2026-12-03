import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../core/theme/sutradhaar_tokens.dart';

/// Pre-allocated typed-array buffers for zero-GC 60fps 3D particle simulation.
/// Mirrors the exact 2,600 coalescing nebula particles + 450 starfield particles.
class NebulaParticleData {
  static const int particleCount = 2600;
  static const int starCount = 450;

  // Coalescing Nebula Typed Arrays (x, y, z interleaved)
  final Float32List startPositions = Float32List(particleCount * 3);
  final Float32List targetPositions = Float32List(particleCount * 3);
  final Float32List currentPositions = Float32List(particleCount * 3);
  final Float32List projectedXY = Float32List(particleCount * 2);
  final Float32List projectedScale = Float32List(particleCount);
  final List<Color> particleColors = List<Color>.filled(
    particleCount,
    SutradhaarTokens.particleAmber,
  );

  // Ambient Deep-Space Starfield Typed Arrays
  final Float32List starPositions = Float32List(starCount * 3);

  NebulaParticleData({int? seed}) {
    generate(seed: seed);
  }

  void generate({int? seed}) {
    final rng = math.Random(seed);

    for (int i = 0; i < particleCount; i++) {
      final i3 = i * 3;

      // Outer spherical distribution: rStart in [3.8, 10.6]
      final rStart = 3.8 + rng.nextDouble() * 6.8;
      final thetaStart = rng.nextDouble() * math.pi * 2.0;
      final phiStart = math.acos(2.0 * rng.nextDouble() - 1.0);

      final sinPhi = math.sin(phiStart);
      startPositions[i3] = rStart * sinPhi * math.cos(thetaStart);
      startPositions[i3 + 1] = rStart * sinPhi * math.sin(thetaStart);
      startPositions[i3 + 2] = rStart * math.cos(phiStart);

      // 24% dense core sphere vs 76% spiral orbital ring
      final isCore = i < particleCount * 0.24;
      if (isCore) {
        final u = rng.nextDouble() * math.pi * 2.0;
        final v = math.acos(2.0 * rng.nextDouble() - 1.0);
        final rad = 0.44 * math.pow(rng.nextDouble(), 1.0 / 3.0).toDouble();
        final sinV = math.sin(v);
        targetPositions[i3] = rad * sinV * math.cos(u);
        targetPositions[i3 + 1] = rad * sinV * math.sin(u);
        targetPositions[i3 + 2] = rad * math.cos(v);
      } else {
        final angle = (i / particleCount) * math.pi * 14.0;
        final ringRadius = 1.48 + math.sin(angle * 3.0) * 0.14;
        final spread = (rng.nextDouble() - 0.5) * 0.18;
        final effectiveR = ringRadius + spread;
        targetPositions[i3] = math.cos(angle) * effectiveR;
        targetPositions[i3 + 1] =
            math.sin(angle) * effectiveR * 0.42 + math.sin(angle * 2.0) * 0.22;
        targetPositions[i3 + 2] = math.sin(angle) * effectiveR;
      }

      // Exact color distribution from React source
      if (isCore) {
        particleColors[i] = (i % 2 == 0)
            ? SutradhaarTokens.particleWhite
            : SutradhaarTokens.particleAmber;
      } else {
        final mod = i % 3;
        if (mod == 0) {
          particleColors[i] = SutradhaarTokens.particleAmber;
        } else if (mod == 1) {
          particleColors[i] = SutradhaarTokens.particleCyan;
        } else {
          particleColors[i] = SutradhaarTokens.particleRose;
        }
      }
    }

    // 450 Deep-space background stars
    for (int i = 0; i < starCount; i++) {
      final i3 = i * 3;
      starPositions[i3] = (rng.nextDouble() - 0.5) * 14.0;
      starPositions[i3 + 1] = (rng.nextDouble() - 0.5) * 18.0;
      starPositions[i3 + 2] = -2.0 - rng.nextDouble() * 8.0;
    }
  }
}
