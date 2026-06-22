import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class FreelancingPage extends StatefulWidget {
  const FreelancingPage({super.key});

  @override
  State<FreelancingPage> createState() => _FreelancingPageState();
}

class _FreelancingPageState extends State<FreelancingPage> {
  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  double _total = 0;

  void _calculate() {
    double h = double.tryParse(_hoursController.text) ?? 0;
    double r = double.tryParse(_rateController.text) ?? 0;
    setState(() => _total = h * r);
    FocusScope.of(context).unfocus();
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
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroSection(context)
                          .animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 32),
                      _buildDailyTip(context),
                      const SizedBox(height: 48), // Mission 1
                      _buildSectionHeader(context, 'أشهر منصات العمل الحر', Remix.global_line),
                      const SizedBox(height: 24),
                      _buildPlatformsList(context),
                      const SizedBox(height: 48), // Mission 1
                      _buildSectionHeader(context, 'حاسبة أجر المشروع', Remix.calculator_line),
                      const SizedBox(height: 24),
                      _buildWageCalculator(context),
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
          Text('دليل العمل الحر', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('انطلق كمستقل 🚀', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text('تعلم كيف تحول مهاراتك البرمجية إلى دخل مادي مستدام.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildDailyTip(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Remix.lightbulb_fill, color: AppTheme.accentGold, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('نصيحة اليوم', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  'ابدأ بمشاريع صغيرة بأسعار منخفضة لتبني سمعة قوية ومعرض أعمال جذاب يجذب كبار العملاء مستقبلاً.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5, color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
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

  Widget _buildPlatformsList(BuildContext context) {
    final platforms = [
      {'name': 'Upwork', 'icon': Remix.global_line, 'color': Colors.green},
      {'name': 'Freelancer', 'icon': Remix.briefcase_line, 'color': Colors.blue},
      {'name': 'Fiverr', 'icon': Remix.money_dollar_circle_line, 'color': Colors.teal},
      {'name': 'Khamsat', 'icon': Remix.copper_coin_line, 'color': Colors.orange},
      {'name': 'Mostaql', 'icon': Remix.user_star_line, 'color': Colors.purple},
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: platforms.length,
        itemBuilder: (context, index) {
          final p = platforms[index];
          return Container(
            width: 100,
            margin: const EdgeInsets.only(left: 16),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(p['icon'] as IconData, color: (p['color'] as Color).withValues(alpha: 0.8), size: 32),
                  const SizedBox(height: 12),
                  Text(p['name'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ).animate().fadeIn(delay: (index * 100).ms).scale(begin: const Offset(0.9, 0.9));
        },
      ),
    );
  }

  Widget _buildWageCalculator(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildInput('عدد الساعات المتوقع', _hoursController, Remix.time_line)),
              const SizedBox(width: 16),
              Expanded(child: _buildInput('سعر الساعة (\$)', _rateController, Remix.money_dollar_circle_line)),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52, // Mission 4
            child: ElevatedButton(
              onPressed: _calculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
              ),
              child: const Text('احسب الإجمالي المتوقع', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          if (_total > 0)
            Container(
              margin: const EdgeInsets.only(top: 32),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  const Text('ميزانية المشروع التقريبية', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text('\$$_total', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.successGreen))
                      .animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.accentGold),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.white24, size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}
