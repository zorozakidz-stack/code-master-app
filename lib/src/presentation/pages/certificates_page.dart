import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/repositories/user_repository.dart';
import '../widgets/glass_card.dart';

class CertificatesPage extends StatefulWidget {
  const CertificatesPage({super.key});

  @override
  State<CertificatesPage> createState() => _CertificatesPageState();
}

class _CertificatesPageState extends State<CertificatesPage> {
  List<Map<String, dynamic>> _certificates = [];
  bool _isLoading = true;
  String _userName = 'طالب';

  @override
  void initState() {
    super.initState();
    _loadCertificates();
  }

  Future<void> _loadCertificates() async {
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      final certs = await db.query('certificates', orderBy: 'created_at DESC');
      setState(() {
        _certificates = certs;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
    try {
      final user = await sl<UserRepository>().getUser();
      _userName = user.name;
    } catch (_) {}
  }

  Future<void> _shareCertificate(Map<String, dynamic> cert) async {
    final courseName = (cert['course_name'] as String?)?.replaceAll('_', ' ').toUpperCase() ?? 'شهادة دورة';
    final score = cert['score'] as int? ?? 0;
    final total = cert['total'] as int? ?? 0;
    final dateStr = cert['created_at'] as String? ?? '';
    final certId = cert['id'] as String? ?? '------';
    final date = dateStr.isNotEmpty ? dateStr.substring(0, 10) : '';
    final pct = total > 0 ? (score * 100 / total).toStringAsFixed(0) : '0';

    final shareText = '🎓 شهادة إتمام دورة\n\n'
        'الاسم: $_userName\n'
        'الدورة: $courseName\n'
        'النتيجة: $score/$total ($pct%)\n'
        'التاريخ: $date\n'
        'المعرف الفريد: $certId\n\n'
        '--- Code Master ---';

    await SharePlus.instance.share(
      ShareParams(text: shareText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(context, 'شهاداتي المكتسبة', Remix.award_fill),
                      const SizedBox(height: 24),
                      _buildMyCertificates(context),
                      const SizedBox(height: 48),
                      _buildSectionHeader(context, 'شهادات بانتظارك', Remix.lock_2_line),
                      const SizedBox(height: 24),
                      _buildAvailableCertificates(context),
                      const SizedBox(height: 48),
                      _buildSectionHeader(context, 'الشهادات الاحترافية', Remix.vip_crown_fill),
                      const SizedBox(height: 24),
                      _buildPaidCertificates(context),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text('الشهادات والميداليات', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.share_line, color: AppTheme.accentGold, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accentGold, size: 24),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
      ],
    );
  }

  Widget _buildMyCertificates(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_certificates.isEmpty) {
      return GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Remix.award_line, color: Colors.white24, size: 64),
            const SizedBox(height: 16),
            const Text('لم تحصل على أي شهادة بعد', style: TextStyle(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 8),
            Text('أكمل الدورات واجتاز الاختبار النهائي للحصول على الشهادات', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    return Column(
      children: _certificates.asMap().entries.map((entry) {
        final i = entry.key;
        final c = entry.value;
        final courseName = (c['course_name'] as String?)?.replaceAll('_', ' ').toUpperCase() ?? 'شهادة دورة';
        final score = c['score'] as int? ?? 0;
        final total = c['total'] as int? ?? 0;
        final dateStr = c['created_at'] as String? ?? '';
        final date = dateStr.isNotEmpty ? dateStr.substring(0, 10) : '';
        final certId = c['id'] as String? ?? '------';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Remix.award_fill, color: AppTheme.accentGold, size: 24),
              ),
              title: Text(courseName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16)),
              subtitle: Text('النتيجة: $score/$total • $date\nالمعرف: ${certId.length > 8 ? certId.substring(0, 8) : certId}...', style: const TextStyle(fontSize: 11, color: Colors.white54)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Remix.share_line, color: AppTheme.accentGold, size: 20),
                    onPressed: () => _shareCertificate(c),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Remix.download_cloud_2_line, color: AppTheme.accentGold),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(delay: (i * 100).ms).slideX(begin: 0.1, end: 0);
      }).toList(),
    );
  }

  Widget _buildAvailableCertificates(BuildContext context) {
    final certs = [
      {'name': 'شهادة C++', 'req': 'إكمال 60 درساً متقدماً', 'progress': 0.4},
      {'name': 'شهادة SQL & Databases', 'req': 'إكمال 25 درساً وتطبيق عملي', 'progress': 0.8},
    ];

    return Column(
      children: certs.asMap().entries.map((entry) {
        final i = entry.key;
        final c = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), shape: BoxShape.circle),
                      child: const Icon(Remix.medal_line, color: Colors.white24, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['name'] as String, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('المتطلبات: ${c['req']}', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                        ],
                      ),
                    ),
                    Text('${((c['progress'] as double) * 100).toInt()}%', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 20),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4)),
                    ),
                    AnimatedContainer(
                      duration: 1.seconds,
                      height: 8,
                      width: (MediaQuery.of(context).size.width - 96) * (c['progress'] as double),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 10, spreadRadius: 2),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (i * 200).ms + 400.ms).slideY(begin: 0.1, end: 0);
      }).toList(),
    );
  }

  Widget _buildPaidCertificates(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppTheme.accentGold.withValues(alpha: 0.2),
      child: Column(
        children: [
          const Icon(Remix.verified_badge_fill, color: AppTheme.accentGold, size: 64)
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(delay: 2.seconds, duration: 2.seconds),
          const SizedBox(height: 24),
          const Text(
            'احصل على شهادة احترافية معتمدة وموثقة باسمك الكامل لتعزيز ملفك الشخصي.',
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.6), 
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildPaidOption('شهادة موثقة رقمياً (PDF)', '5\$'),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 24),
          _buildPaidOption('شهادة معتمدة مع نسخة ورقية فاخرة', '15\$'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52, // Mission 4
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
                elevation: 8,
                shadowColor: AppTheme.accentGold.withValues(alpha: 0.4),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('طلب شهادة احترافية الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(width: 12),
                  Icon(Remix.arrow_left_s_line, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildPaidOption(String title, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold, fontSize: 14)),
        ),
      ],
    );
  }
}
