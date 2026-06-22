import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/models/exercise_model.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../services/star_service.dart';
import '../../services/pyodide_service.dart';

class ExercisePage extends StatefulWidget {
  final String lessonId;

  const ExercisePage({super.key, required this.lessonId});

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  List<ExerciseModel> _exercises = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _quickPractice = false;
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    final exercises = await sl<LessonRepository>().getExercisesByLesson(widget.lessonId);
    setState(() {
      _exercises = exercises;
      _isLoading = false;
      if (exercises.isNotEmpty) {
        _codeController.text = exercises.first.initialCode;
      }
    });
  }

  Future<String> _executeCode(String code) async {
    if (PyodideService.instance.isAvailable) {
      final result = await PyodideService.instance.runPython(code);
      return result;
    }
    return '';
  }

  Future<void> _submitSolution() async {
    final current = _exercises[_currentIndex];
    final code = _codeController.text.trim();
    
    if (code.isEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(24),
          title: Column(
            children: [
              const Icon(Remix.close_circle_fill, color: AppTheme.errorRed, size: 64)
                  .animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 16),
              const Text('❌ خطأ. حاول مرة أخرى', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'يرجى كتابة الكود الخاص بك قبل الإرسال.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 150,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('حسناً'),
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        contentPadding: const EdgeInsets.all(24),
        content: const Row(
          children: [
            SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentGold)),
            SizedBox(width: 16),
            Text('جاري تنفيذ الكود...', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      ),
    );

    final output = await _executeCode(code);
    if (!mounted) return;
    Navigator.pop(context);

    final isCorrect = current.expectedOutput.isNotEmpty
        ? output.trim() == current.expectedOutput.trim()
        : output.trim().isNotEmpty;

    if (isCorrect) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(24),
          title: Column(
            children: [
              const Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 64)
                  .animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 16),
              const Text('✅ صحيح! أحسنت', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'لقد قمت بحل التمرين بنجاح. استمر في التألق!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 150,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    if (!_quickPractice) {
                      await sl<UserRepository>().addCoins(3);
                    }
                    _nextExercise();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('التالي'),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(24),
          title: Column(
            children: [
              const Icon(Remix.close_circle_fill, color: AppTheme.errorRed, size: 64)
                  .animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 16),
              const Text('❌ خطأ. حاول مرة أخرى', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (output.isNotEmpty && current.expectedOutput.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مخرجاتك: "$output"', style: const TextStyle(color: Color(0xFF27C93F), fontFamily: 'monospace', fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('المتوقع: "${current.expectedOutput}"', style: const TextStyle(color: AppTheme.accentGold, fontFamily: 'monospace', fontSize: 13)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                current.hint.isNotEmpty
                    ? 'تلميح: ${current.hint}'
                    : 'حاول قراءة الكود مرة أخرى. تأكد من استخدام الدالة الصحيحة.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 150,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('حاول مرة أخرى'),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _runCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى كتابة كود أولاً قبل التشغيل'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        contentPadding: const EdgeInsets.all(24),
        content: const Row(
          children: [
            SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentGold)),
            SizedBox(width: 16),
            Text('جاري التنفيذ...', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      ),
    );

    final output = await _executeCode(code);
    if (!mounted) return;
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        title: const Row(
          children: [
            Icon(Remix.terminal_box_line, color: AppTheme.successGreen, size: 24),
            SizedBox(width: 12),
            Text('مخرجات الكود', style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: Container(
          constraints: const BoxConstraints(maxHeight: 300, maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('> $code', style: const TextStyle(color: Colors.green, fontFamily: 'monospace', fontSize: 13)),
                const SizedBox(height: 12),
                Container(height: 1, color: Colors.white10),
                const SizedBox(height: 12),
                Text(
                  output.isNotEmpty ? output : '✓ تم التنفيذ بنجاح (بدون مخرجات)',
                  style: TextStyle(
                    color: output.isNotEmpty ? const Color(0xFF27C93F) : Colors.white70,
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
    );
  }

  void _nextExercise() {
    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _codeController.text = _exercises[_currentIndex].initialCode;
      });
    } else {
      context.push('/quiz', extra: widget.lessonId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_exercises.isEmpty) return const Scaffold(body: Center(child: Text('No exercises found')));

    final current = _exercises[_currentIndex];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              if (_quickPractice)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  color: Colors.grey.withValues(alpha: 0.15),
                  child: Row(
                    children: [
                      const Icon(Remix.flask_line, color: Colors.grey, size: 16),
                      const SizedBox(width: 8),
                      Text('وضع التدريب السريع - لن يتم حفظ التقدم', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(current)
                          .animate().fadeIn().slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 32),
                      _buildCodeEditor()
                          .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 24),
                      _buildActions()
                          .animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 48),
                      _buildSubmitButton()
                          .animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.95, 0.95)),
                      const SizedBox(height: 40),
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
          Text('تمرين تطبيقي', style: Theme.of(context).textTheme.titleLarge),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => setState(() => _quickPractice = !_quickPractice),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _quickPractice ? Colors.grey.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _quickPractice ? Colors.grey : Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Remix.flask_line, size: 14, color: _quickPractice ? Colors.grey : Colors.white54),
                      const SizedBox(width: 4),
                      Text('تدريب', style: TextStyle(fontSize: 11, color: _quickPractice ? Colors.grey : Colors.white54)),
                    ],
                  ),
                ),
              ),
              _buildProgressIndicator(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Text(
        '${_currentIndex + 1} / ${_exercises.length}',
        style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildHeader(ExerciseModel current) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(current.title, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
        const SizedBox(height: 12),
        Text(current.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildCodeEditor() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E), // Mission 2: surfaceDark
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            ),
            child: const Row(
              children: [
                CircleAvatar(radius: 5, backgroundColor: Color(0xFFFF5F56)),
                SizedBox(width: 8),
                CircleAvatar(radius: 5, backgroundColor: Color(0xFFFFBD2E)),
                SizedBox(width: 8),
                CircleAvatar(radius: 5, backgroundColor: Color(0xFF27C93F)),
                Spacer(),
                Icon(Remix.terminal_box_line, color: Colors.white24, size: 16),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _codeController,
              maxLines: null,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 14, color: Color(0xFFE1E1E1)),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.all(20),
                border: InputBorder.none,
                hintText: 'اكتب الكود هنا...',
                hintStyle: TextStyle(color: Colors.white24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _runCode,
              icon: const Icon(Remix.play_fill, size: 20),
              label: const Text("تشغيل الكود"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () async {
                if (!await StarService.instance.useStars(1, reason: 'عرض تلميح في التمرين')) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('⭐ ليس لديك نجوم كافية! اكسب نجوماً من خلال مشاهدة الإعلانات في الخريطة.'),
                        backgroundColor: AppTheme.warningOrange,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                  return;
                }
                final hint = _exercises[_currentIndex].hint;
                final message = hint.isNotEmpty
                    ? hint
                    : 'حاول قراءة الكود مرة أخرى. تأكد من استخدام الدالة الصحيحة.';
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('💡 تلميح: $message'),
                      backgroundColor: AppTheme.accentGold.withValues(alpha: 0.9),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              },
              icon: const Icon(Remix.lightbulb_line, size: 20),
              label: const Text("عرض التلميح"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accentGold,
                side: const BorderSide(color: AppTheme.accentGold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52, // Mission 4
      child: ElevatedButton(
        onPressed: _submitSolution,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentGold,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
          elevation: 8,
          shadowColor: AppTheme.accentGold.withValues(alpha: 0.4),
        ),
        child: const Text("تسليم الحل والتحقق", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
