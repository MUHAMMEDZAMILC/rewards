import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/reward.dart';
import '../theme/app_theme.dart';

class PendingRewardCard extends StatefulWidget {
  final Reward reward;
  final VoidCallback onTap;

  const PendingRewardCard({
    super.key,
    required this.reward,
    required this.onTap,
  });

  @override
  State<PendingRewardCard> createState() => _PendingRewardCardState();
}

class _PendingRewardCardState extends State<PendingRewardCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isScratched = widget.reward.isScratched;

    return GestureDetector(
      onTap: isScratched ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isScratched
                  ? const LinearGradient(
                      colors: [AppTheme.surfaceColor, AppTheme.cardBackground],
                    )
                  : _buildShimmerGradient(),
              boxShadow: isScratched
                  ? []
                  : [
                      BoxShadow(
                        color: AppTheme.goldColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: child,
          );
        },
        child: _buildCardContent(isScratched),
      ),
    );
  }

  LinearGradient _buildShimmerGradient() {
    final v = _shimmerController.value;
    return LinearGradient(
      colors: const [
        Color(0xFF8B6914),
        Color(0xFFD4A017),
        Color(0xFFFFD700),
        Color(0xFFF5C842),
        Color(0xFFD4A017),
        Color(0xFF8B6914),
      ],
      stops: [
        0.0,
        (v - 0.3).clamp(0.0, 1.0),
        v.clamp(0.0, 1.0),
        (v + 0.1).clamp(0.0, 1.0),
        (v + 0.3).clamp(0.0, 1.0),
        1.0,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      transform: GradientRotation(v * 2 * math.pi),
    );
  }

  Widget _buildCardContent(bool isScratched) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          if (!isScratched) _buildPatternOverlay(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!isScratched) ...[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.touch_app_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Scratch\nto Reveal',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '₹${widget.reward.paymentAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else ...[
                  Icon(
                    AppTheme.rewardIcon(widget.reward.type),
                    color: AppTheme.primaryColor(widget.reward.type)
                        .withValues(alpha: 0.5),
                    size: 32,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.reward.displayTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.primaryColor(widget.reward.type)
                          .withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Scratched',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternOverlay() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _DiamondPatternPainter(),
      ),
    );
  }
}

class _DiamondPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const spacing = 20.0;
    for (double x = 0; x < size.width + spacing; x += spacing) {
      for (double y = 0; y < size.height + spacing; y += spacing) {
        final path = Path()
          ..moveTo(x, y - 6)
          ..lineTo(x + 6, y)
          ..lineTo(x, y + 6)
          ..lineTo(x - 6, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DiamondPatternPainter oldDelegate) => false;
}
