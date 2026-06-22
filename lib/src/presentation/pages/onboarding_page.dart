import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../../data/repositories/course_repository.dart';
import '../../config/dependencies.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  String? _selectedLevel;
  String? _selectedCourse;
  String? _selectedHours;
  List<Map<String, String>> _availableCourses = [];

  final List<OnboardingData> _pages = [
    OnboardingData(
      icon: Remix.code_box_fill,
      title: 'مرحباً بك في Code Master',
      description: 'الموسوعة التقنية الشاملة لتعلم البرمجة من الصفر للاحتراف.',
    ),
    OnboardingData(
      icon: Remix.book_open_fill,
      title: 'تعلم من الصفر للاحتراف',
      description: 'أكثر من 15 مساراً تعليمياً تفاعلياً مصمماً من قبل خبراء.',
    ),
    OnboardingData(
      icon: Remix.gamepad_fill,
      title: 'تعلم باللعب',
      description: 'ألعاب تفاعلية وتحديات ومسابقات تجعل التعلم أكثر متعة.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final courses = await sl<CourseRepository>().getActiveCourses();
    setState(() {
      _availableCourses = courses.map((c) => {'id': c.id, 'title': c.title}).toList();
    });
  }

  void _onFinish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_first_time', false);
    if (_selectedLevel != null) await prefs.setString('skill_level', _selectedLevel!);
    if (_selectedCourse != null) await prefs.setString('favorite_course', _selectedCourse!);
    if (_selectedHours != null) await prefs.setString('study_hours', _selectedHours!);
    if (mounted) {
      context.go('/login');
    }
  }

  bool get _isQuestionnairePage => _currentPage == _pages.length;
  int get _totalPages => _pages.length + 1;

  Widget _buildQuestionnaire(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Remix.user_settings_line, size: 80, color: AppTheme.accentGold),
          const SizedBox(height: 24),
          Text('خصص تجربتك التعليمية', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          const Text('سيساعدنا هذا في تقديم المحتوى المناسب لك', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 32),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('مستوى المهارة', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 12),
                _buildChoiceGroup(['مبتدئ', 'متوسط', 'متقدم'], _selectedLevel, (v) => setState(() => _selectedLevel = v)),
                const SizedBox(height: 20),
                const Text('المسار المفضل', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _availableCourses.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final course = _availableCourses[i];
                      final isSelected = _selectedCourse == course['id'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCourse = course['id']),
                        child: AnimatedContainer(
                          duration: 200.ms,
                          width: 100,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.accentGold.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isSelected ? AppTheme.accentGold : Colors.white10),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(course['title']!, style: TextStyle(color: isSelected ? AppTheme.accentGold : Colors.white70, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const Text('ساعات الدراسة اليومية', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 12),
                _buildChoiceGroup(['أقل من ساعة', '1-2 ساعات', '2-3 ساعات', '3+ ساعات'], _selectedHours, (v) => setState(() => _selectedHours = v)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceGroup(List<String> options, String? selected, Function(String) onSelected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = selected == opt;
        return GestureDetector(
          onTap: () => onSelected(opt),
          child: AnimatedContainer(
            duration: 200.ms,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppTheme.accentGold : Colors.white10),
            ),
            child: Text(opt, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF121212), Color(0xFF1B1B3A)],
          ),
        ),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: _totalPages,
              itemBuilder: (context, index) {
                if (index == _pages.length) {
                  return _buildQuestionnaire(context);
                }
                final page = _pages[index];
                return Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(page.icon, size: 100, color: AppTheme.accentGold),
                      const SizedBox(height: 40),
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        page.description,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            
            // Bottom Controls
            Positioned(
              bottom: 60,
              left: 24,
              right: 24,
              child: Column(
                children: [
                  // Custom Dot Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _totalPages,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? AppTheme.accentGold : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_isQuestionnairePage) {
                          _onFinish();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGold,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _isQuestionnairePage ? 'ابدأ الآن' : 'التالي',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  if (!_isQuestionnairePage)
                    TextButton(
                      onPressed: _onFinish,
                      child: const Text(
                        'تخطي',
                        style: TextStyle(color: Colors.white54),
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
}

class OnboardingData {
  final IconData icon;
  final String title;
  final String description;

  OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
  });
}
