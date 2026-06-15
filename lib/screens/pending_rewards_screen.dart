import 'package:flutter/material.dart';
import '../models/reward.dart';
import '../theme/app_theme.dart';
import '../widgets/pending_reward_card.dart';
import 'scratch_reveal_screen.dart';

class PendingRewardsScreen extends StatefulWidget {
  const PendingRewardsScreen({super.key});

  @override
  State<PendingRewardsScreen> createState() => _PendingRewardsScreenState();
}

class _PendingRewardsScreenState extends State<PendingRewardsScreen>
    with SingleTickerProviderStateMixin {
  late List<Reward> _rewards;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _rewards = List.from(sampleRewards);
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Reward> get _pendingRewards =>
      _rewards.where((r) => !r.isScratched).toList();

  List<Reward> get _scratchedRewards =>
      _rewards.where((r) => r.isScratched).toList();

  Future<void> _openScratchScreen(Reward reward) async {
    final scratched = await showRewardReveal(context, reward);
    if (scratched && mounted) {
      setState(() {
        final idx = _rewards.indexWhere((r) => r.id == reward.id);
        if (idx != -1) _rewards[idx].isScratched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRewardGrid(_pendingRewards, pending: true),
                _buildRewardGrid(_scratchedRewards, pending: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.backgroundDark,
          border: Border(
            bottom: BorderSide(
              color: AppTheme.cashGreen.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
        ),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: Colors.white),
            ),
          ),
          title: const Text('Brand Deals'),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.help_outline_rounded,
                    size: 20, color: Colors.white70),
                onPressed: _showHelpDialog,
                padding: const EdgeInsets.all(8),
                constraints:
                    const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B6914), AppTheme.goldColor],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.card_giftcard_rounded, size: 16),
                const SizedBox(width: 6),
                Text('Pending (${_pendingRewards.length})'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline_rounded, size: 16),
                const SizedBox(width: 6),
                Text('Scratched (${_scratchedRewards.length})'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardGrid(List<Reward> rewards, {required bool pending}) {
    if (rewards.isEmpty) {
      return _buildEmptyState(pending);
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: rewards.length,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        return _AnimatedGridItem(
          index: index,
          child: PendingRewardCard(
            reward: reward,
            onTap: () => _openScratchScreen(reward),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool pending) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            pending
                ? Icons.card_giftcard_outlined
                : Icons.check_circle_outline_rounded,
            size: 64,
            color: Colors.white12,
          ),
          const SizedBox(height: 16),
          Text(
            pending ? 'No pending rewards' : 'No scratched rewards yet',
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (pending) ...[
            const SizedBox(height: 8),
            const Text(
              'Make a payment to earn rewards',
              style: TextStyle(color: Colors.white24, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('How it works',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HelpRow(icon: Icons.payment_rounded, text: 'Make a payment'),
            SizedBox(height: 12),
            _HelpRow(
                icon: Icons.card_giftcard_rounded,
                text: 'Get a scratch card reward'),
            SizedBox(height: 12),
            _HelpRow(
                icon: Icons.touch_app_rounded,
                text: 'Scratch to reveal your prize'),
            SizedBox(height: 12),
            _HelpRow(
                icon: Icons.emoji_events_rounded,
                text: 'Win cash, coins, or vouchers!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!',
                style: TextStyle(color: AppTheme.goldColor)),
          ),
        ],
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HelpRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.goldColor, size: 20),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}

class _AnimatedGridItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedGridItem({required this.index, required this.child});

  @override
  State<_AnimatedGridItem> createState() => _AnimatedGridItemState();
}

class _AnimatedGridItemState extends State<_AnimatedGridItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + widget.index * 60),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
