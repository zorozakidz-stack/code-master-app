import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../services/ad_service.dart';
import '../widgets/glass_card.dart';

class EarnCoinsPage extends StatefulWidget {
  const EarnCoinsPage({super.key});

  @override
  State<EarnCoinsPage> createState() => _EarnCoinsPageState();
}

class _EarnCoinsPageState extends State<EarnCoinsPage> {
  List<Map<String, dynamic>> _followRequests = [];
  Map<String, bool> _visitedPlatforms = {};
  bool _isLoading = true;

  final List<Map<String, dynamic>> _platforms = [
    {
      'id': 'tiktok_1',
      'name': 'TikTok - الحساب الأول',
      'username': '@dermabmz',
      'icon': Remix.tiktok_fill,
      'iconColor': Colors.white,
      'visitReward': 50,
      'followReward': 150,
      'url': 'https://www.tiktok.com/@dermabmz'
    },
    {
      'id': 'tiktok_2',
      'name': 'TikTok - الحساب الثاني',
      'username': '@zoroai96dr',
      'icon': Remix.tiktok_fill,
      'iconColor': Colors.white,
      'visitReward': 50,
      'followReward': 150,
      'url': 'https://www.tiktok.com/@zoroai96dr'
    },
    {
      'id': 'youtube',
      'name': 'YouTube',
      'username': '@AntlgntAi',
      'icon': Remix.youtube_fill,
      'iconColor': Colors.red,
      'visitReward': 50,
      'followReward': 200,
      'url': 'https://www.youtube.com/@AntlgntAi'
    },
    {
      'id': 'telegram_1',
      'name': 'Telegram - الحساب الأول',
      'username': '@DZALG2',
      'icon': Remix.telegram_fill,
      'iconColor': Colors.blue,
      'visitReward': 30,
      'followReward': 100,
      'url': 'https://t.me/DZALG2'
    },
    {
      'id': 'instagram',
      'name': 'Instagram',
      'username': '@Zaki.bouchouka',
      'icon': Remix.instagram_fill,
      'iconColor': Colors.pink,
      'visitReward': 50,
      'followReward': 150,
      'url': 'https://www.instagram.com/Zaki.bouchouka'
    },
    {
      'id': 'telegram_2',
      'name': 'Telegram - الحساب الثاني',
      'username': '@DeveloperZoro16',
      'icon': Remix.telegram_fill,
      'iconColor': Colors.blue,
      'visitReward': 30,
      'followReward': 100,
      'url': 'https://t.me/DeveloperZoro16'
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final db = await DatabaseHelper.instance.database;
    
    Map<String, bool> visited = {};
    for (var p in _platforms) {
      visited[p['id']] = prefs.getBool('visited_${p['id']}') ?? false;
    }

    final List<Map<String, dynamic>> maps = await db!.query('follow_requests');

    setState(() {
      _visitedPlatforms = visited;
      _followRequests = maps;
      _isLoading = false;
    });
  }

  Future<void> _handleVisit(Map platform) async {
    final String url = platform['url'];
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      final prefs = await SharedPreferences.getInstance();
      final bool alreadyVisited = prefs.getBool('visited_${platform['id']}') ?? false;

      if (!alreadyVisited) {
        await sl<UserRepository>().addCoins(platform['visitReward']);
        await prefs.setBool('visited_${platform['id']}', true);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم منحك ${platform['visitReward']} كوينز لزيارة ${platform['name']}! 🎉'),
              backgroundColor: AppTheme.successGreen,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16), // Mission 1
            ),
          );
        }
        _loadStatus();
      }
    }
  }

  void _showFollowVerifyDialog(Map platform) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), // Mission 1
        contentPadding: const EdgeInsets.all(24), // Mission 1
        title: Text('إثبات المتابعة (${platform['name']})', style: Theme.of(context).textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'يرجى إدخال اسم المستخدم الخاص بك الذي تابعتنا به لنتحقق من الطلب.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'اسم المستخدم الخاص بك',
                hintStyle: const TextStyle(color: Colors.white24),
                enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white10), borderRadius: BorderRadius.circular(16)),
                focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: AppTheme.accentGold), borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isEmpty) return;
              final db = await DatabaseHelper.instance.database;
              await db!.insert('follow_requests', {
                'id': const Uuid().v4(),
                'platform': platform['id'],
                'platform_username': platform['username'],
                'user_entered_username': controller.text,
                'reward_coins': platform['followReward'],
                'status': 'pending',
                'created_at': DateTime.now().toIso8601String(),
              });
              Navigator.pop(context);
              _loadStatus();
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 45)),
            child: const Text('إرسال للتحقق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('اكسب كوينز 💰'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
              children: [
                const GlassCard(
                  child: Text(
                    'قم بزيارة ومتابعة حساباتنا الرسمية للحصول على مكافآت ضخمة من الكوينز! 🚀✨',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1, end: 0),
                const SizedBox(height: 32), // Mission 1
                _buildRewardedAdSection(),
                const SizedBox(height: 32),
                ..._platforms.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Map p = entry.value;
                  return _buildPlatformItem(p)
                      .animate().fadeIn(delay: (idx * 100).ms).slideY(begin: 0.1, end: 0);
                }),
                const SizedBox(height: 48), // Mission 1
              ],
            ),
      ),
    );
  }

  Widget _buildRewardedAdSection() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Remix.vidicon_line, color: AppTheme.accentGold, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('شاهد إعلان فيديو', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('احصل على +50 كوينز مقابل مشاهدة إعلان فيديو قصير', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _watchRewardedAd,
              icon: const Icon(Remix.play_circle_line, size: 20),
              label: const Text('مشاهدة إعلان (+50 كوينز)', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _watchRewardedAd() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastAdDate = prefs.getString('last_rewarded_ad_date') ?? '';
    final adsToday = prefs.getInt('rewarded_ads_today') ?? 0;

    if (lastAdDate == today && adsToday >= 5) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لقد وصلت للحد الأقصى اليومي (5 إعلانات). عد غداً!'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    AdService.instance.loadRewardedAd(
      onAdLoaded: (rewardedAd) {
        rewardedAd.show(
          onUserEarnedReward: (ad, reward) async {
            await sl<UserRepository>().addCoins(50);
            if (lastAdDate == today) {
              await prefs.setInt('rewarded_ads_today', adsToday + 1);
            } else {
              await prefs.setString('last_rewarded_ad_date', today);
              await prefs.setInt('rewarded_ads_today', 1);
            }
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('+50 كوينز! شكراً لمشاهدتك الإعلان 🎉'),
                  backgroundColor: AppTheme.successGreen,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        );
      },
      onAdFailedToLoad: (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تعذر تحميل الإعلان: ${error.message}'),
              backgroundColor: AppTheme.errorRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }

  Widget _buildPlatformItem(Map p) {
    final bool visited = _visitedPlatforms[p['id']] ?? false;
    final followReq = _followRequests.firstWhere((r) => r['platform'] == p['id'], orElse: () => {});
    final String followStatus = followReq.isNotEmpty ? followReq['status'] : 'none';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // Mission 1
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(p['icon'], color: p['iconColor'], size: 48) // Mission 8: Large icons
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(duration: 3.seconds),
                const SizedBox(width: 16), // Mission 1
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['name'], style: Theme.of(context).textTheme.titleLarge),
                      Text(p['username'], style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.accentGold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildVisitButton(p, visited),
                ),
                const SizedBox(width: 12), // Mission 1: 12dp between buttons
                Expanded(
                  child: _buildFollowButton(p, visited, followStatus),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitButton(Map p, bool visited) {
    return ElevatedButton.icon(
      onPressed: visited ? null : () => _handleVisit(p),
      icon: Icon(visited ? Icons.check : Remix.external_link_line, size: 18),
      label: Text(visited ? 'تمت الزيارة' : 'زيارة وربح (+${p['visitReward']})', style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: visited ? Colors.white10 : AppTheme.accentGold.withValues(alpha: 0.1),
        foregroundColor: visited ? Colors.white24 : AppTheme.accentGold,
        side: BorderSide(color: visited ? Colors.white.withValues(alpha: 0.05) : AppTheme.accentGold),
        elevation: 0,
      ),
    );
  }

  Widget _buildFollowButton(Map p, bool visited, String status) {
    if (!visited) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Remix.lock_line, size: 18),
        label: const Text('متابعة (مغلق)', style: TextStyle(fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.05),
          foregroundColor: Colors.white24,
          elevation: 0,
        ),
      );
    }

    if (status == 'pending') {
      return Container(
        height: 52, // Mission 4
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Remix.time_line, color: Colors.orange, size: 18),
            SizedBox(width: 8),
            Text('قيد المراجعة ⏳', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    if (status == 'confirmed') {
      return Container(
        height: 52, // Mission 4
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: AppTheme.successGreen, size: 18),
            SizedBox(width: 8),
            Text('تمت المتابعة ✓', style: TextStyle(color: AppTheme.successGreen, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: () => _showFollowVerifyDialog(p),
      icon: const Icon(Remix.user_add_line, size: 18),
      label: Text('متابعة وربح (+${p['followReward']})', style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.successGreen.withValues(alpha: 0.1),
        foregroundColor: AppTheme.successGreen,
        side: const BorderSide(color: AppTheme.successGreen),
        elevation: 0,
      ),
    );
  }
}
