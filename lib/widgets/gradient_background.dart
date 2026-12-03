import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Midnight gradient with soft glowing orbs — LumiServe's signature backdrop.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Stack(
        children: [
          const Positioned(
            top: -90,
            right: -70,
            child: _GlowOrb(size: 280, color: AppColors.coral),
          ),
          const Positioned(
            bottom: -110,
            left: -90,
            child: _GlowOrb(size: 320, color: AppColors.mint),
          ),
          const Positioned(
            top: 240,
            left: -50,
            child: _GlowOrb(size: 150, color: AppColors.violet),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.45),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
