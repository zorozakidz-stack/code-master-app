import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class PodcastsPage extends StatefulWidget {
  const PodcastsPage({super.key});

  @override
  State<PodcastsPage> createState() => _PodcastsPageState();
}

class _PodcastsPageState extends State<PodcastsPage> {
  List<Map<String, dynamic>> _podcasts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPodcasts();
  }

  Future<void> _loadPodcasts() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db!.query('podcasts', orderBy: 'created_at DESC');
    setState(() {
      _podcasts = maps;
      _isLoading = false;
    });
  }

  void _showTranscript(Map<String, dynamic> podcast) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Remix.chat_voice_fill, color: AppTheme.accentGold, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(podcast['title'], style: Theme.of(context).textTheme.titleLarge),
                          Text('المقدم: ${podcast['host']}', style: const TextStyle(color: AppTheme.accentGold, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Remix.close_line, color: Colors.white54)),
                  ],
                ),
              ),
                Divider(color: Colors.white.withValues(alpha: 0.05), height: 40),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  children: [
                    Text(
                      podcast['transcript'],
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 2.0, color: Colors.white.withValues(alpha: 0.8)),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                            itemCount: _podcasts.length,
                            itemBuilder: (context, index) {
                              final pod = _podcasts[index];
                              return _buildPodcastCard(pod, index);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text('بودكاست تقني', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.notification_3_line, color: AppTheme.accentGold, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildPodcastCard(Map pod, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        onTap: () => _showTranscript(pod as Map<String, dynamic>),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 12, spreadRadius: -2),
                    ],
                  ),
                  child: const Icon(Remix.mic_2_fill, color: Colors.black, size: 32),
                ).animate(onPlay: (controller) => controller.repeat())
                 .shimmer(duration: 2.seconds, delay: (index * 200).ms),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pod['title'], style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(pod['host'], style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10)),
                  child: Text('${pod['duration_minutes']} د', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              pod['description'], 
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5), 
              maxLines: 2, 
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildTag(pod['category']),
                const SizedBox(width: 8),
                _buildTag(pod['difficulty'], isSecondary: true),
                const Spacer(),
                const Text('قراءة النص', style: TextStyle(color: AppTheme.accentGold, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                const Icon(Remix.arrow_left_s_line, color: AppTheme.accentGold, size: 16),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0),
    );
  }

  Widget _buildTag(String label, {bool isSecondary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSecondary ? Colors.white.withValues(alpha: 0.05) : AppTheme.accentGold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isSecondary ? Colors.white.withValues(alpha: 0.05) : AppTheme.accentGold.withValues(alpha: 0.1)),
      ),
      child: Text(
        label, 
        style: TextStyle(
          color: isSecondary ? Colors.white54 : AppTheme.accentGold, 
          fontSize: 11, 
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
