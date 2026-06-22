import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firebase_service.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final _lessonTitleController = TextEditingController();
  final _lessonContentController = TextEditingController();
  final _challengeTitleController = TextEditingController();
  final _challengeDescController = TextEditingController();
  String _selectedCourse = 'python';
  bool _isPublishing = false;

  Future<void> _publishLesson() async {
    if (_lessonTitleController.text.isEmpty) return;
    setState(() => _isPublishing = true);
    
    final id = const Uuid().v4();
    await FirebaseService.instance.addContent('lessons', {
      'id': id,
      'title': _lessonTitleController.text,
      'content': _lessonContentController.text,
      'course_id': _selectedCourse,
      'order_index': 99,
      'created_at': DateTime.now().toIso8601String(),
    });

    _lessonTitleController.clear();
    _lessonContentController.clear();
    setState(() => _isPublishing = false);
    if (mounted) _showSuccessSnackBar('تم نشر الدرس بنجاح!');
  }

  Future<void> _publishChallenge() async {
    if (_challengeTitleController.text.isEmpty) return;
    setState(() => _isPublishing = true);

    final id = const Uuid().v4();
    await FirebaseService.instance.addContent('challenges', {
      'id': id,
      'title': _challengeTitleController.text,
      'description': _challengeDescController.text,
      'reward_xp': 50,
      'date': DateTime.now().toIso8601String(),
    });

    _challengeTitleController.clear();
    _challengeDescController.clear();
    setState(() => _isPublishing = false);
    if (mounted) _showSuccessSnackBar('تم نشر التحدي بنجاح!');
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Remix.checkbox_circle_fill, color: Colors.white),
            const SizedBox(width: 12),
            Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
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
                      _buildHeader(context)
                          .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                      const SizedBox(height: 32),
                      _buildSectionHeader(context, 'نشر دروس تعليمية', Remix.book_open_fill),
                      const SizedBox(height: 24),
                      _buildLessonForm(context),
                      const SizedBox(height: 48), // Mission 1
                      _buildSectionHeader(context, 'نشر تحديات برمجية', Remix.trophy_fill),
                      const SizedBox(height: 24),
                      _buildChallengeForm(context),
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
          Text('لوحة الإدارة المركزية', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('تحكم في المحتوى ⚙️', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text('أضف دروساً وتحديات جديدة لإثراء تجربة المستخدمين.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
      ],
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

  Widget _buildLessonForm(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildTextField('عنوان الدرس', _lessonTitleController, Remix.heading),
          const SizedBox(height: 16),
          _buildTextField('محتوى الدرس (Markdown)', _lessonContentController, Remix.text, maxLines: 6),
          const SizedBox(height: 16),
          _buildCourseDropdown(),
          const SizedBox(height: 32),
          _buildPublishButton(_publishLesson),
        ],
      ),
    );
  }

  Widget _buildChallengeForm(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildTextField('عنوان التحدي', _challengeTitleController, Remix.flag_2_line),
          const SizedBox(height: 16),
          _buildTextField('وصف التحدي', _challengeDescController, Remix.chat_quote_line, maxLines: 4),
          const SizedBox(height: 32),
          _buildPublishButton(_publishChallenge),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.white38, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseDropdown() {
    final courses = ['python', 'javascript', 'html_css', 'cybersecurity', 'blockchain'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('المسار التعليمي', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCourse,
              isExpanded: true,
              dropdownColor: AppTheme.surfaceDark,
              icon: const Icon(Remix.arrow_down_s_line, color: AppTheme.accentGold),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              items: courses.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _selectedCourse = v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPublishButton(VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52, // Mission 4
      child: ElevatedButton(
        onPressed: _isPublishing ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentGold,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
        ),
        child: _isPublishing 
          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Remix.send_plane_fill, size: 20),
                SizedBox(width: 12),
                Text('نشر المحتوى الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
      ),
    );
  }
}
