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
    with TickerProviderStateMixin {
  late final AnimationController _shimmer;
  late final AnimationController _ripple;
  late final AnimationController _pressCtrl;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();
    _ripple = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
  }

  @override
  void dispose() {
    _shimmer.dispose();
    _ripple.dispose();
    _pressCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails d) {
    if (widget.reward.isScratched) return;
    _pressCtrl.forward();
  }

  void _onTapUp(TapUpDetails d) {
    _pressCtrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _pressCtrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isScratched = widget.reward.isScratched;

    return GestureDetector(
      onTapDown: isScratched ? null : _onTapDown,
      onTapUp: isScratched ? null : _onTapUp,
      onTapCancel: isScratched ? null : _onTapCancel,
      child: AnimatedBuilder(
        animation: Listenable.merge([_shimmer, _ripple, _pressCtrl]),
        builder: (_, child) {
          final scale = 1.0 - _pressCtrl.value * 0.04;
          return Transform.scale(
            scale: scale,
            child: isScratched
                ? _buildScratched()
                : _buildPending(),
          );
        },
      ),
    );
  }

  // ── Pending (unscratched) card ─────────────────────────────────────────────
  Widget _buildPending() {
    final v = _shimmer.value;
    final rp = _ripple.value;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: const [
            Color(0xFF4A2800),
            Color(0xFF8B5E00),
            Color(0xFFD4A017),
            Color(0xFFFFD700),
            Color(0xFFF5C518),
            Color(0xFFD4A017),
            Color(0xFF8B5E00),
            Color(0xFF4A2800),
          ],
          stops: [
            0.0,
            (v - 0.35).clamp(0.0, 1.0),
            (v - 0.15).clamp(0.0, 1.0),
            v.clamp(0.0, 1.0),
            (v + 0.1).clamp(0.0, 1.0),
            (v + 0.3).clamp(0.0, 1.0),
            (v + 0.5).clamp(0.0, 1.0),
            1.0,
          ],
          begin: const Alignment(-1, -1),
          end: const Alignment(1, 1),
          transform: GradientRotation(v * math.pi * 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.goldColor.withValues(alpha: 0.35 + 0.15 * rp),
            blurRadius: 14 + 6 * rp,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Ribbon / diagonal pattern background
            Positioned.fill(
              child: CustomPaint(
                painter: _RibbonPainter(
                  color: Colors.white.withValues(alpha: 0.06),
                  phase: _shimmer.value,
                ),
              ),
            ),
            // Ripple ring
            Positioned.fill(
              child: CustomPaint(
                painter: _RipplePainter(progress: rp),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Coin icon with glow
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFFFFF9C4), Color(0xFFB8860B)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.goldColor.withValues(alpha: 0.7),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.monetization_on_rounded,
                        color: Color(0xFF5C3D02),
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'TAP TO\nREVEAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '₹${widget.reward.paymentAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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

  // ── Scratched (revealed) card ──────────────────────────────────────────────
  Widget _buildScratched() {
    final type = widget.reward.type;
    final primary = AppTheme.primaryColor(type);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppTheme.backgroundDark,
            AppTheme.surfaceColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: primary.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                AppTheme.rewardIcon(type),
                color: primary.withValues(alpha: 0.55),
                size: 34,
              ),
              const SizedBox(height: 8),
              Text(
                widget.reward.displayTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  color: primary.withValues(alpha: 0.75),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Revealed',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ribbon diagonal-stripe painter (like the screenshot's gold card texture)
// ─────────────────────────────────────────────────────────────────────────────
class _RibbonPainter extends CustomPainter {
  final Color color;
  final double phase;
  const _RibbonPainter({required this.color, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    const gap = 28.0;
    final offset = phase * gap;
    final diag = size.width + size.height;
    for (double d = -diag + offset; d < diag; d += gap) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RibbonPainter o) =>
      o.color != color || o.phase != phase;
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated expanding ring (pulse)
// ─────────────────────────────────────────────────────────────────────────────
class _RipplePainter extends CustomPainter {
  final double progress;
  const _RipplePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = math.sqrt(cx * cx + cy * cy);
    final r = maxR * 0.35 * progress;
    final opacity = (1.0 - progress) * 0.25;

    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RipplePainter o) => o.progress != progress;
}
