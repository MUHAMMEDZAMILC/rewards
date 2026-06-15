import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/reward.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public entry-point: shows the reveal overlay from the pending-rewards screen.
// ─────────────────────────────────────────────────────────────────────────────
Future<bool> showRewardReveal(BuildContext context, Reward reward) async {
  final result = await Navigator.of(context).push<bool>(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.transparent,
      pageBuilder: (_, a1, a2) => _RewardRevealPage(reward: reward),
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 250),
    ),
  );
  return result ?? false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Full-screen overlay page (background blurs + darkens behind the card)
// ─────────────────────────────────────────────────────────────────────────────
class _RewardRevealPage extends StatefulWidget {
  final Reward reward;
  const _RewardRevealPage({required this.reward});

  @override
  State<_RewardRevealPage> createState() => _RewardRevealPageState();
}

class _RewardRevealPageState extends State<_RewardRevealPage>
    with TickerProviderStateMixin {
  // ── Animation phases ──────────────────────────────────────────────────────
  // 1) Backdrop fade-in
  // 2) Card scale-up (enlarge)
  // 3) Card flip (Y-axis) revealing reward face
  // 4) Confetti burst, then fade out
  // 5) Button spring-in

  late final AnimationController _backdropCtrl;
  late final AnimationController _scaleCtrl;
  late final AnimationController _flipCtrl;
  late final AnimationController _confettiCtrl;
  late final AnimationController _buttonCtrl;
  late final AnimationController _glowCtrl;

  late final Animation<double> _backdropOpacity;
  late final Animation<double> _cardScale;
  late final Animation<double> _flipAngle;   // 0 → π
  late final Animation<double> _confettiProgress;
  late final Animation<double> _buttonScale;
  late final Animation<double> _glowPulse;

  bool _showButton = false;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();

    _backdropCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 320));
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 520));
    _flipCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _confettiCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2800));
    _buttonCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);

    _backdropOpacity = CurvedAnimation(
        parent: _backdropCtrl, curve: Curves.easeOut);
    _cardScale = Tween<double>(begin: 0.55, end: 1.0).animate(
        CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeOutBack));
    _flipAngle = Tween<double>(begin: 0, end: math.pi).animate(
        CurvedAnimation(parent: _flipCtrl, curve: Curves.easeInOutCubic));
    _confettiProgress = CurvedAnimation(
        parent: _confettiCtrl, curve: Curves.easeOut);
    _buttonScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _buttonCtrl, curve: Curves.elasticOut));
    _glowPulse = CurvedAnimation(
        parent: _glowCtrl, curve: Curves.easeInOut);

    _runSequence();
  }

  Future<void> _runSequence() async {
    // 1) Backdrop
    await _backdropCtrl.forward();
    // 2) Scale up
    await _scaleCtrl.forward();
    // small pause so user sees the card face
    await Future.delayed(const Duration(milliseconds: 200));
    // 3) Flip
    await _flipCtrl.forward();
    // 4) Confetti (non-awaited — let it play while button appears)
    if (widget.reward.type != RewardType.noReward) {
      setState(() => _showConfetti = true);
      _confettiCtrl.forward().then((_) {
        if (mounted) setState(() => _showConfetti = false);
      });
    }
    // 5) Button
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() => _showButton = true);
      _buttonCtrl.forward();
    }
  }

  @override
  void dispose() {
    _backdropCtrl.dispose();
    _scaleCtrl.dispose();
    _flipCtrl.dispose();
    _confettiCtrl.dispose();
    _buttonCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _dismiss() => Navigator.of(context).pop(true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Blurred / darkened backdrop ──────────────────────────────────
          FadeTransition(
            opacity: _backdropOpacity,
            child: GestureDetector(
              onTap: _showButton ? _dismiss : null,
              child: Container(
                color: Colors.black.withValues(alpha: 0.82),
              ),
            ),
          ),

          // ── Confetti ────────────────────────────────────────────────────
          if (_showConfetti)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _confettiCtrl,
                builder: (ctx, _) => CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _confettiProgress.value,
                    primaryColor:
                        AppTheme.primaryColor(widget.reward.type),
                  ),
                  size: Size.infinite,
                ),
              ),
            ),

          // ── Card (scale + flip) ─────────────────────────────────────────
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge(
                  [_scaleCtrl, _flipCtrl, _glowCtrl]),
              builder: (ctx, _) {
                final flip = _flipAngle.value;
                final showBack = flip > math.pi / 2;
                // Counter-rotate back face so it isn't mirrored
                final displayFlip =
                    showBack ? flip - math.pi : flip;

                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0015)
                    ..rotateY(displayFlip),
                  child: ScaleTransition(
                    scale: _cardScale,
                    child: showBack
                        ? _RevealCard(
                            reward: widget.reward,
                            glowPulse: _glowPulse.value,
                            showButton: _showButton,
                            buttonScale: _buttonScale,
                            onClaim: _dismiss,
                          )
                        : _FrontCard(reward: widget.reward),
                  ),
                );
              },
            ),
          ),

          // ── Safe-area close hint ─────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: FadeTransition(
              opacity: _backdropOpacity,
              child: GestureDetector(
                onTap: _showButton ? _dismiss : null,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white54, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Front face — shown BEFORE flip (gold shimmer card with icon)
// ─────────────────────────────────────────────────────────────────────────────
class _FrontCard extends StatefulWidget {
  final Reward reward;
  const _FrontCard({required this.reward});

  @override
  State<_FrontCard> createState() => _FrontCardState();
}

class _FrontCardState extends State<_FrontCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (ctx, _) {
        final v = _shimmer.value;
        return Container(
          width: 300,
          height: 400,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: const [
                Color(0xFF5C3D02),
                Color(0xFF8B6914),
                Color(0xFFD4A017),
                Color(0xFFFFD700),
                Color(0xFFF5C518),
                Color(0xFFD4A017),
                Color(0xFF8B6914),
                Color(0xFF5C3D02),
              ],
              stops: [
                0.0,
                (v - 0.4).clamp(0.0, 1.0),
                (v - 0.2).clamp(0.0, 1.0),
                v.clamp(0.0, 1.0),
                (v + 0.1).clamp(0.0, 1.0),
                (v + 0.3).clamp(0.0, 1.0),
                (v + 0.5).clamp(0.0, 1.0),
                1.0,
              ],
              begin: const Alignment(-1, -1),
              end: const Alignment(1, 1),
              transform: GradientRotation(v * math.pi),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.goldColor.withValues(alpha: 0.55),
                blurRadius: 40,
                spreadRadius: 4,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _DiamondPatternPainter(
                color: Colors.white.withValues(alpha: 0.07)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Big coin / icon ring
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFF9C4), Color(0xFFB8860B)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.goldColor.withValues(alpha: 0.6),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      AppTheme.rewardIcon(widget.reward.type),
                      color: const Color(0xFF5C3D02),
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'TAP TO REVEAL',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your Reward',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 32),
                // Sparkle dots row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final active = (v * 5).floor() % 5 == i;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 10 : 6,
                      height: active ? 10 : 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.3),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Back / Reveal face — shown AFTER flip
// ─────────────────────────────────────────────────────────────────────────────
class _RevealCard extends StatelessWidget {
  final Reward reward;
  final double glowPulse;
  final bool showButton;
  final Animation<double> buttonScale;
  final VoidCallback onClaim;

  const _RevealCard({
    required this.reward,
    required this.glowPulse,
    required this.showButton,
    required this.buttonScale,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final type = reward.type;
    final isNoReward = type == RewardType.noReward;
    final primary = AppTheme.primaryColor(type);
    final date = reward.paymentDate;
    final dateStr =
        '${_month(date.month)} ${date.day}, ${date.year}';

    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppTheme.rewardGradient(type),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.5 + 0.3 * glowPulse),
            blurRadius: 40 + 16 * glowPulse,
            spreadRadius: 4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: CustomPaint(
        painter:
            _DotPatternPainter(color: Colors.white.withValues(alpha: 0.06)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          child: Column(
            children: [
              // Top stars label
              if (!isNoReward)
                Text(
                  '✦  You Won  ✦',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              const SizedBox(height: 12),

              // Icon circle
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.15),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  AppTheme.rewardIcon(type),
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),

              // Amount / value
              _buildValue(type, isNoReward),

              const SizedBox(height: 6),

              // Type label
              Text(
                _typeLabel(type),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: isNoReward ? 22 : 19,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
              ),

              if (!isNoReward && reward.voucherCode != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    reward.voucherCode!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],

              const Spacer(),

              // Divider + payment info
              Container(height: 1,
                  color: Colors.white.withValues(alpha: 0.15)),
              const SizedBox(height: 12),
              Text(
                'For Payment of ₹${reward.paymentAmount.toStringAsFixed(0)}'
                ' using\n${reward.paymentMethod} on $dateStr',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 11.5,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 16),

              // Claim button
              if (showButton)
                ScaleTransition(
                  scale: buttonScale,
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: onClaim,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isNoReward
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.white,
                        foregroundColor: isNoReward
                            ? Colors.white
                            : primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        isNoReward ? 'Back to Deals' : 'Claim Reward',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildValue(RewardType type, bool isNoReward) {
    if (isNoReward) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Icon(
          Icons.sentiment_dissatisfied_rounded,
          color: Colors.white.withValues(alpha: 0.5),
          size: 44,
        ),
      );
    }

    final String raw = switch (type) {
      RewardType.cash =>
        '₹${reward.amount!.toStringAsFixed(0)}',
      RewardType.coin => '${reward.coins}',
      RewardType.voucher =>
        '₹${reward.amount!.toStringAsFixed(0)}',
      RewardType.noReward => '',
    };

    return Text(
      raw,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 64,
        fontWeight: FontWeight.w900,
        height: 1,
        letterSpacing: -1,
      ),
    );
  }

  String _typeLabel(RewardType type) => switch (type) {
        RewardType.cash => 'Cashback',
        RewardType.coin =>
          'Gold Coin${(reward.coins ?? 0) > 1 ? 's' : ''}',
        RewardType.voucher => 'Shop Voucher',
        RewardType.noReward => 'Better Luck\nNext Time',
      };

  String _month(int m) => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m - 1];
}

// ─────────────────────────────────────────────────────────────────────────────
// Painters
// ─────────────────────────────────────────────────────────────────────────────
class _DiamondPatternPainter extends CustomPainter {
  final Color color;
  const _DiamondPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const s = 22.0;
    for (double x = 0; x < size.width + s; x += s) {
      for (double y = 0; y < size.height + s; y += s) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 7)
            ..lineTo(x + 7, y)
            ..lineTo(x, y + 7)
            ..lineTo(x - 7, y)
            ..close(),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DiamondPatternPainter o) => o.color != color;
}

class _DotPatternPainter extends CustomPainter {
  final Color color;
  const _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    const s = 18.0;
    for (double x = 0; x < size.width; x += s) {
      for (double y = 0; y < size.height; y += s) {
        canvas.drawCircle(Offset(x, y), 1.4, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPatternPainter o) => o.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
// Confetti
// ─────────────────────────────────────────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;

  static final _rng = math.Random(7);
  static final _pieces = List.generate(100, (i) => _Piece(_rng, i));

  const _ConfettiPainter({required this.progress, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pieces) {
      final t = (progress * 1.6 + p.offset).clamp(0.0, 1.0);
      if (t == 0) continue;

      final x = p.startX * size.width;
      // Pieces start just above center and fall to bottom
      final startY = size.height * 0.35;
      final endY = size.height + 100;
      final y = startY + t * (endY - startY);
      final wobble = math.sin(t * math.pi * 3 + p.phase) * 40 * (1 - t);

      final opacity =
          t < 0.08 ? t / 0.08 : t > 0.75 ? (1.0 - t) / 0.25 : 1.0;

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x + wobble, y);
      canvas.rotate(p.rotation + t * math.pi * 3);

      if (p.isRect) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero,
                width: p.size,
                height: p.size * 0.45),
            const Radius.circular(2),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.progress != progress;
}

class _Piece {
  final double startX, offset, phase, rotation, size;
  final bool isRect;
  final Color color;

  _Piece(math.Random r, int i)
      : startX = r.nextDouble(),
        offset = r.nextDouble() * 0.4,
        phase = r.nextDouble() * math.pi * 2,
        rotation = r.nextDouble() * math.pi * 2,
        size = 7 + r.nextDouble() * 9,
        isRect = r.nextBool(),
        color = _kColors[i % _kColors.length];

  static const _kColors = [
    Color(0xFFFFD700),
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF96CEB4),
    Color(0xFFFFEAA7),
    Color(0xFFDDA0DD),
    Color(0xFFFF9F43),
    Color(0xFF00D2D3),
    Color(0xFFFECA57),
  ];
}
