import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../../config/responsive.dart';
import '../../config/dependencies.dart';
import '../../data/models/lesson_model.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/bookmark_repository.dart';
import '../../services/ad_service.dart';
import '../../config/gradients.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/ad_banner.dart';
import '../../services/tts_service.dart';
import '../../services/daily_reward_service.dart';
import '../../services/achievement_service.dart';
import '../../services/review_service.dart';
import '../../services/star_service.dart';
import '../../services/lesson_history_service.dart';
import '../../services/cloud_backup_service.dart';

class LessonDetailPage extends StatefulWidget {
  final String lessonId;

  const LessonDetailPage({super.key, required this.lessonId});

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  LessonModel? _lesson;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isSpeaking = false;
  double _ttsProgress = 0.0;
  bool _doubleXp = false;
  bool _isBookmarked = false;
  bool _isFocusMode = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadLesson();
    _initTtsListeners();
  }

  void _initTtsListeners() {
    TtsService.instance.engine.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    
    TtsService.instance.engine.setProgressHandler((text, start, end, word) {
      if (mounted && text.isNotEmpty) {
        setState(() => _ttsProgress = end / text.length);
      }
    });
  }

  @override
  void dispose() {
    _saveScrollPosition();
    _scrollController.dispose();
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _saveScrollPosition() async {
    if (_lesson == null) return;
    if (!_scrollController.hasClients) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('scroll_pos_${widget.lessonId}', _scrollController.offset);
  }

  Future<void> _restoreScrollPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble('scroll_pos_${widget.lessonId}');
    if (saved != null && saved > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(saved.clamp(0, _scrollController.position.maxScrollExtent));
        }
      });
    }
  }

  Future<void> _loadLesson() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      final lesson = await sl<LessonRepository>().getLessonById(widget.lessonId);
      if (lesson != null) {
        await sl<LessonRepository>().markLessonAsAccessed(lesson.id);
        try {
          await LessonHistoryService.instance.recordView(lesson.id, lesson.title, lesson.courseId);
        } catch (_) {}
      }
      bool bookmarked = false;
      try {
        bookmarked = await sl<BookmarkRepository>().isBookmarked(widget.lessonId);
      } catch (_) {}
      setState(() {
        _lesson = lesson;
        _isBookmarked = bookmarked;
        _isLoading = false;
      });
      _restoreScrollPosition();
    } catch (e) {
      setState(() {
        _errorMessage = "عذراً، فشل تحميل تفاصيل الدرس. يرجى إعادة المحاولة.";
        _isLoading = false;
      });
    }
  }

  Future<void> _completeLesson() async {
    if (_lesson == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 20),
            SizedBox(width: 12),
            Text('✅ تم إكمال الدرس بنجاح'),
          ]),
          backgroundColor: Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      await sl<LessonRepository>().completeLesson(_lesson!.id);
    } catch (_) {}
    try {
      final xpGained = _doubleXp ? _lesson!.xpReward * 2 : _lesson!.xpReward;
      await sl<UserRepository>().addXP(xpGained);
      await sl<UserRepository>().addCoins(5);
    } catch (_) {}
    try {
      await DailyRewardService.instance.incrementDailyLessonCount();
    } catch (_) {}
    try {
      final totalCompleted = await sl<LessonRepository>().getCompletedLessonCount();
      if (mounted) {
        await AchievementService.instance.checkLessonMilestones(totalCompleted, context);
      }
      await ReviewService.instance.scheduleReview(_lesson!.id);
      if (await DailyRewardService.instance.shouldShowDailyGift()) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => DailyRewardDialog(
              title: 'هدية اليوم! 🎁',
              description: 'لقد أكملت 3 دروس اليوم!',
              rewardText: '+20 عملة معدنية',
              icon: Remix.gift_fill,
              onClaim: () => DailyRewardService.instance.claimDailyGift(),
            ),
          );
        }
        _navigateToExercise();
        return;
      }
      final shouldShowInterstitial = totalCompleted % 3 == 0;
      if (shouldShowInterstitial) {
        _showInterstitialWithSkip();
        return;
      }
    } catch (_) {}
    try {
      await CloudBackupService.instance.backupToCloud();
    } catch (_) {}
    _navigateToExercise();
  }

  void _showInterstitialWithSkip() {
    AdService.instance.loadInterstitialAd(
      onAdLoaded: (ad) {
        ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _navigateToExercise();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _navigateToExercise();
          },
        );
        ad.show();
      },
      onAdFailedToLoad: (error) {
        _navigateToExercise();
      },
    );
  }

  void _navigateToExercise() {
    if (mounted) {
      context.push('/exercise', extra: _lesson!.id);
    }
  }

  LinearGradient _getGradientForCourse(String courseId) {
    final id = courseId.toLowerCase();
    if (id.contains('python')) return AppGradients.pythonGradient;
    if (id.contains('javascript')) return AppGradients.javascriptGradient;
    if (id.contains('java')) return AppGradients.javaGradient;
    if (id.contains('cpp')) return AppGradients.cppGradient;
    if (id.contains('dart')) return AppGradients.dartGradient;
    if (id.contains('sql')) return AppGradients.sqlGradient;
    if (id.contains('html') || id.contains('css')) return AppGradients.htmlCssGradient;
    if (id.contains('cyber')) return AppGradients.cybersecurityGradient;
    if (id.contains('kali')) return AppGradients.kaliGradient;
    if (id.contains('network')) return AppGradients.networkingGradient;
    if (id.contains('automation')) return AppGradients.automationGradient;
    if (id.contains('cloud')) return AppGradients.cloudGradient;
    if (id.contains('block')) return AppGradients.blockchainGradient;
    if (id.contains('iot')) return AppGradients.iotGradient;
    if (id.contains('robot')) return AppGradients.roboticsGradient;
    return AppGradients.defaultGradient;
  }

  Future<void> _toggleTts() async {
    if (_lesson == null) return;

    if (_isSpeaking) {
      await TtsService.instance.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await TtsService.instance.speakMixed(_lesson!.content);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Remix.error_warning_line, size: 64, color: AppTheme.accentGold),
              const SizedBox(height: 16),
              Text(_errorMessage!, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadLesson,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (_lesson == null) return const Scaffold(body: Center(child: Text('الدرس غير موجود')));

    if (_lesson!.content.isEmpty && _lesson!.codeExample.isEmpty) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Remix.information_line, size: 64, color: AppTheme.accentGold),
                  const SizedBox(height: 24),
                  const Text(
                    'عذراً، هذا الدرس غير متوفر حالياً',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'المحتوى قيد الإعداد. يرجى المحاولة لاحقاً.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Remix.arrow_right_line),
                    label: const Text('العودة للقائمة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        return Scaffold(
          body: _isFocusMode
              ? _buildFocusModeLayout(context, settingsState)
              : _buildNormalLayout(context, settingsState),
        );
      },
    );
  }

  Widget _buildNormalLayout(BuildContext context, SettingsState settingsState) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _lesson!.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  gradient: _getGradientForCourse(_lesson!.courseId),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      _lesson!.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.9, 0.9)),
                  ),
                ),
              ),
            ),
            actions: [
              if (settingsState.ttsEnabled)
                IconButton(
                  icon: Icon(_isSpeaking ? Remix.stop_circle_line : Remix.volume_up_line, color: AppTheme.accentGold, size: 24),
                  onPressed: _toggleTts,
                ),
              IconButton(
                icon: Icon(Remix.fullscreen_line, color: Colors.white, size: 24),
                tooltip: 'وضع التركيز',
                onPressed: () => setState(() => _isFocusMode = true),
              ),
              IconButton(
                icon: Icon(_isBookmarked ? Remix.bookmark_fill : Remix.bookmark_line, color: _isBookmarked ? AppTheme.accentGold : Colors.white, size: 24),
                onPressed: () async {
                  await sl<BookmarkRepository>().toggleBookmark(widget.lessonId, _lesson!.title, _lesson!.courseId);
                  setState(() => _isBookmarked = !_isBookmarked);
                },
              ),
            ],
            bottom: _isSpeaking ? PreferredSize(
              preferredSize: const Size.fromHeight(2),
              child: LinearProgressIndicator(
                value: _ttsProgress,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
                minHeight: 2,
              ),
            ) : null,
          ),
        ],
        body: _buildLessonBody(context),
      ),
    );
  }

  Widget _buildFocusModeLayout(BuildContext context, SettingsState settingsState) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
      child: Stack(
        children: [
          _buildLessonBody(context),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Remix.fullscreen_exit_line, color: Colors.white, size: 22),
              ),
              onPressed: () => setState(() => _isFocusMode = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonBody(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveBreakpoints.padding(context) * 2,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_lesson!.imagePath != null && _lesson!.imagePath!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  _lesson!.imagePath!,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      gradient: AppGradients.defaultGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: Icon(Remix.image_line, color: AppTheme.accentGold, size: 48),
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95)),
            ),
          _buildLessonInfo()
              .animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 32),
          _buildContentCard()
              .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 32),
          _buildCodeExample()
              .animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
          if (_lesson!.videoUrl != null && _lesson!.videoUrl!.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildVideoButton()
                .animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0),
          ],
          const SizedBox(height: 48),
          _buildNextButton()
              .animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 60),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: AdBannerWidget(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLessonInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_lesson!.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
        const SizedBox(height: 24),
        Row(
          children: [
            _buildBadge(context, Remix.time_line, "${_lesson!.durationMinutes} دقائق"),
            const SizedBox(width: 12),
            _buildBadge(context, Remix.star_line, "${_lesson!.xpReward} XP", isGold: true),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(BuildContext context, IconData icon, String text, {bool isGold = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isGold ? AppTheme.accentGold.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isGold ? AppTheme.accentGold.withValues(alpha: 0.2) : Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isGold ? AppTheme.accentGold : Colors.white70),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 13, color: isGold ? AppTheme.accentGold : Colors.white70, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildContentCard() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Remix.book_read_line, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 12),
              Text('محتوى الدرس', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 16),
          DirectionalText(
            _lesson!.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.8),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeExample() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Remix.code_s_slash_line, color: AppTheme.accentGold, size: 20),
            const SizedBox(width: 12),
            Text("مثال برمجى", style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E), // Mission 2: #1E1E2E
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        CircleAvatar(radius: 5, backgroundColor: Color(0xFFFF5F56)),
                        SizedBox(width: 8),
                        CircleAvatar(radius: 5, backgroundColor: Color(0xFFFFBD2E)),
                        SizedBox(width: 8),
                        CircleAvatar(radius: 5, backgroundColor: Color(0xFF27C93F)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Remix.file_copy_line, color: Colors.white38, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _lesson!.codeExample));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('تم نسخ الكود بنجاح! 📋'),
                            backgroundColor: AppTheme.successGreen,
                            behavior: SnackBarBehavior.floating,
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DirectionalText(
                    _lesson!.codeExample,
                    style: const TextStyle(
                      fontFamily: 'monospace', 
                      fontSize: 14, 
                      color: Color(0xFFE1E1E1),
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      String lang = 'Python';
                      final id = _lesson!.courseId.toLowerCase();
                      if (id.contains('python')) lang = 'Python';
                      else if (id.contains('javascript')) lang = 'JavaScript';
                      else if (id.contains('java')) lang = 'Java';
                      else if (id.contains('cpp')) lang = 'C++';
                      else if (id.contains('dart')) lang = 'Dart';
                      else if (id.contains('sql')) lang = 'SQL';
                      
                      context.push('/code-lab', extra: {
                        'code': _lesson!.codeExample,
                        'language': lang,
                      });
                    },
                    icon: const Icon(Remix.flask_line, size: 18),
                    label: const Text('جرب بنفسك في المختبر 🧪'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentGold,
                      side: const BorderSide(color: AppTheme.accentGold),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    return Column(
      children: [
        if (!_doubleXp)
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () async {
                if (await StarService.instance.useStars(1, reason: 'مضاعفة XP')) {
                  setState(() => _doubleXp = true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('⭐ تم تفعيل مضاعفة XP!'), backgroundColor: AppTheme.successGreen, behavior: SnackBarBehavior.floating),
                    );
                  }
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('⭐ ليس لديك نجوم كافية!'), backgroundColor: AppTheme.warningOrange, behavior: SnackBarBehavior.floating),
                  );
                }
              },
              icon: Icon(_doubleXp ? Remix.checkbox_circle_fill : Remix.star_line, size: 16),
              label: Text(_doubleXp ? 'مضاعفة XP مفعلة ✅' : '⨯2 استخدم نجمة لمضاعفة XP', style: const TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _doubleXp ? AppTheme.successGreen : AppTheme.accentGold,
                side: BorderSide(color: _doubleXp ? AppTheme.successGreen : AppTheme.accentGold.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _completeLesson,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              shadowColor: AppTheme.accentGold.withValues(alpha: 0.4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_doubleXp ? "إكمال (XP مضاعف!)" : "إكمال الدرس والانتقال للتمرين", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(width: 12),
                const Icon(Remix.arrow_right_line, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoButton() {
    String buttonText;
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == 'ar') {
      buttonText = 'شاهد شرح الدرس على يوتيوب';
    } else if (locale == 'fr') {
      buttonText = 'Voir l\'explication sur YouTube';
    } else {
      buttonText = 'Watch Lesson on YouTube';
    }

    return InkWell(
      onTap: () async {
        if (_lesson?.videoUrl != null && _lesson!.videoUrl!.isNotEmpty) {
          final uri = Uri.parse(_lesson!.videoUrl!);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Remix.youtube_fill, color: Colors.red, size: 24),
            const SizedBox(width: 12),
            Text(
              buttonText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
