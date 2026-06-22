import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../../services/leaderboard_service.dart';
import '../widgets/glass_card.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<LeaderboardEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final entries = await LeaderboardService.instance.getLeaderboard();
      if (mounted) {
        setState(() {
          _entries = entries;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  LeaderboardEntry? get _currentUserEntry {
    try {
      return _entries.firstWhere((e) => e.isCurrentUser);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة المتصدرين'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Remix.refresh_line, color: AppTheme.accentGold),
            onPressed: _loadData,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            color: AppTheme.accentGold,
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.accentGold),
                  )
                : _entries.isEmpty
                    ? _buildEmptyState()
                    : CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Remix.trophy_fill, color: AppTheme.accentGold, size: 28),
                                    const SizedBox(width: 12),
                                    Text(
                                      'لوحة المتصدرين',
                                      style: Theme.of(context).textTheme.headlineLarge,
                                    ),
                                  ],
                                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
                                const SizedBox(height: 8),
                                Text(
                                  'أفضل ١٠ متعلمين حسب XP',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
                                ).animate().fadeIn(delay: 200.ms),
                                const SizedBox(height: 32),
                                _buildPodium().animate().fadeIn(delay: 300.ms, duration: 600.ms).slideY(begin: 0.1, end: 0),
                                const SizedBox(height: 40),
                                _buildSectionHeader('قائمة المتصدرين'),
                                const SizedBox(height: 16),
                                ..._buildRankList(),
                                const SizedBox(height: 40),
                                _buildCurrentUserSection().animate().fadeIn(delay: 500.ms, duration: 600.ms).slideY(begin: 0.1, end: 0),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        const SizedBox(height: 120),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Remix.trophy_line, size: 80, color: Colors.white24),
              const SizedBox(height: 24),
              Text(
                'لا توجد بيانات متاحة',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white54),
              ),
              const SizedBox(height: 8),
              Text(
                'ابدأ التعلم لتظهر في لوحة المتصدرين',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white38),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 24,
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    if (_entries.isEmpty) return const SizedBox.shrink();
    final first = _entries[0];
    final second = _entries.length > 1 ? _entries[1] : null;
    final third = _entries.length > 2 ? _entries[2] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildPodiumCard(first, AppTheme.accentGold, Remix.vip_crown_fill),
          const SizedBox(height: 12),
          if (second != null || third != null)
            Row(
              children: [
                if (second != null)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: _buildPodiumCard(second, const Color(0xFFC0C0C0), Remix.medal_fill, compact: true),
                    ),
                  ),
                if (third != null)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: _buildPodiumCard(third, const Color(0xFFCD7F32), Remix.medal_fill, compact: true),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumCard(LeaderboardEntry entry, Color medalColor, IconData medalIcon, {bool compact = false}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: medalColor.withValues(alpha: 0.15),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      ),
      child: GlassCard(
        padding: compact ? const EdgeInsets.all(16) : const EdgeInsets.all(24),
        borderColor: entry.isCurrentUser ? AppTheme.accentGold : medalColor.withValues(alpha: 0.4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(medalIcon, color: medalColor, size: compact ? 32 : 48),
            SizedBox(height: compact ? 8 : 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: medalColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('#${entry.rank}', style: TextStyle(color: medalColor, fontWeight: FontWeight.bold, fontSize: compact ? 12 : 14)),
            ),
            SizedBox(height: compact ? 8 : 12),
            Text(entry.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: medalColor, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            SizedBox(height: compact ? 4 : 8),
            Text('${entry.xp}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('المستوى ${entry.level}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRankList() {
    final top = _entries.length > 10 ? _entries.sublist(0, 10) : _entries;
    final List<Widget> widgets = [];

    for (int i = 3; i < top.length; i++) {
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: _buildRankEntry(top[i]),
      ));
      if (i < top.length - 1) {
        widgets.add(const SizedBox(height: 10));
      }
    }
    return widgets;
  }

  Widget _buildRankEntry(LeaderboardEntry entry) {
    final rank = entry.rank;
    final isCurrentUser = entry.isCurrentUser;

    Color? rankColor;
    if (rank == 1) {
      rankColor = AppTheme.accentGold;
    } else if (rank == 2) {
      rankColor = const Color(0xFFC0C0C0);
    } else if (rank == 3) {
      rankColor = const Color(0xFFCD7F32);
    }

    return GlassCard(
      borderColor: isCurrentUser ? AppTheme.accentGold : null,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isCurrentUser
                  ? AppTheme.goldGradient
                  : rankColor != null
                      ? LinearGradient(colors: [rankColor.withValues(alpha: 0.3), rankColor.withValues(alpha: 0.1)])
                      : LinearGradient(colors: [Colors.white.withValues(alpha: 0.08), Colors.white.withValues(alpha: 0.03)]),
            ),
            child: Center(
              child: Text('$rank', style: TextStyle(color: isCurrentUser ? Colors.black : (rankColor ?? Colors.white70), fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: isCurrentUser ? AppTheme.accentGold : Colors.white, fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.normal)),
                if (isCurrentUser) Text('أنت', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.accentGold)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${entry.xp}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text('المستوى ${entry.level}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentUserSection() {
    final currentUser = _currentUserEntry;
    if (currentUser == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 24,
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text('ترتيبك', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            borderColor: AppTheme.accentGold,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.goldGradient,
                    boxShadow: [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 12)],
                  ),
                  child: Center(child: Icon(Remix.user_fill, color: Colors.black, size: 26)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(currentUser.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('المستوى ${currentUser.level}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('#${currentUser.rank}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${currentUser.xp} XP', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
