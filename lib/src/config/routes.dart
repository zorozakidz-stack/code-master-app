import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/pages/splash_page.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/learn_page.dart';
import '../presentation/pages/lab_page.dart';
import '../presentation/pages/games_page.dart';
import '../presentation/pages/profile_page.dart';
import '../presentation/pages/login_page.dart';
import '../presentation/pages/onboarding_page.dart';
import '../presentation/widgets/bottom_nav_wrapper.dart';

// New Pages Imports
import '../presentation/pages/ai_mentor_page.dart';
import '../presentation/pages/automation_page.dart';
import '../presentation/pages/cloud_page.dart';
import '../presentation/pages/blockchain_page.dart';
import '../presentation/pages/networking_page.dart';
import '../presentation/pages/iot_page.dart';
import '../presentation/pages/robotics_page.dart';
import '../presentation/pages/kali_linux_page.dart';
import '../presentation/pages/cybersecurity_tools_page.dart';
import '../presentation/pages/projects_page.dart';
import '../presentation/pages/certificates_page.dart';
import '../presentation/pages/daily_challenge_page.dart';
import '../presentation/pages/streak_calendar_page.dart';
import '../presentation/pages/learning_path_page.dart';
import '../presentation/pages/ebooks_page.dart';
import '../presentation/pages/podcasts_page.dart';
import '../presentation/pages/news_page.dart';
import '../presentation/pages/jobs_page.dart';
import '../presentation/pages/freelancing_page.dart';
import '../presentation/pages/settings_page.dart';
import '../presentation/pages/help_page.dart';
import '../presentation/pages/privacy_page.dart';
import '../presentation/pages/terms_page.dart';
import '../presentation/pages/shop_page.dart';
import '../presentation/pages/community_page.dart';
import '../presentation/pages/subscription_page.dart';
import '../presentation/pages/about_page.dart';
import '../presentation/pages/code_duel_page.dart';
import '../presentation/pages/missing_piece_page.dart';
import '../presentation/pages/code_castle_page.dart';
import '../presentation/pages/hangman_page.dart';
import '../presentation/pages/memory_game_page.dart';
import '../presentation/pages/leaderboard_page.dart';
import '../presentation/pages/lesson_detail_page.dart';
import '../presentation/pages/exercise_page.dart';
import '../presentation/pages/quiz_page.dart';
import '../presentation/pages/add_job_page.dart';
import '../presentation/pages/job_detail_page.dart';
import '../presentation/pages/admin_panel_page.dart';
import '../presentation/pages/admin_verify_page.dart';
import '../presentation/pages/earn_coins_page.dart';
import '../presentation/pages/landing_page.dart';
import '../presentation/pages/phase_quiz_page.dart';
import '../presentation/pages/course_page.dart';
import '../presentation/pages/library_page.dart';
import '../presentation/pages/code_lab_page.dart';
import '../presentation/pages/final_exam_page.dart';

// Tools Imports
import '../presentation/pages/tools/unit_converter_page.dart';
import '../presentation/pages/tools/password_generator_page.dart';
import '../presentation/pages/tools/percentage_calculator_page.dart';
import '../presentation/pages/tools/bmi_calculator_page.dart';
import '../presentation/pages/tools/age_calculator_page.dart';
import '../presentation/pages/tools/pomodoro_timer_page.dart';
import '../presentation/pages/tools/color_converter_page.dart';
import '../presentation/pages/tools/password_strength_page.dart';
import '../presentation/pages/tools/countdown_page.dart';
import '../presentation/pages/tools/random_number_page.dart';
import '../presentation/pages/tools/data_converter_page.dart';
import '../presentation/pages/tools/dns_lookup_page.dart';
import '../presentation/pages/tools/ping_checker_page.dart';
import '../presentation/pages/tools/qr_generator_page.dart';
import '../presentation/pages/tools/url_shortener_page.dart';
import '../presentation/pages/tools/fake_data_generator_page.dart';
import '../presentation/pages/tools/code_line_counter_page.dart';
import '../presentation/pages/tools/case_converter_page.dart';
import '../presentation/pages/tools/regex_tester_page.dart';
import '../presentation/pages/tools/download_time_calculator_page.dart';
import '../presentation/pages/tools/base64_converter_page.dart';
import '../presentation/pages/tools/hash_generator_page.dart';
import '../presentation/pages/tools/ip_lookup_page.dart';
import '../presentation/pages/tools/subnet_calculator_page.dart';
import '../presentation/pages/tools/date_difference_page.dart';
import '../presentation/pages/tools/currency_converter_page.dart';
import '../presentation/pages/tools/calorie_calculator_page.dart';
import '../presentation/pages/tools/loan_calculator_page.dart';
import '../presentation/pages/tools/savings_calculator_page.dart';
import '../presentation/pages/tools/timezone_converter_page.dart';
import '../presentation/pages/tools/json_formatter_page.dart';
import '../presentation/pages/tools/variable_name_generator_page.dart';
import '../presentation/pages/tools/browser_compatibility_page.dart';
import '../presentation/pages/tools/markdown_editor_page.dart';
import '../presentation/pages/tools/robots_generator_page.dart';
import '../presentation/pages/tools/sitemap_generator_page.dart';
import '../presentation/pages/tools/pagespeed_simulator_page.dart';
import '../presentation/pages/tools/freelance_earnings_page.dart';
import '../presentation/pages/tools/tax_calculator_page.dart';
import '../presentation/pages/tools/email_signature_page.dart';
import '../presentation/pages/tools/html_formatter_page.dart';
import '../presentation/pages/tools/css_formatter_page.dart';
import '../presentation/pages/tools/css_gradient_generator_page.dart';
import '../presentation/pages/tools/box_shadow_generator_page.dart';
import '../presentation/pages/tools/border_radius_generator_page.dart';
import '../presentation/pages/tools/image_to_base64_page.dart';
import '../presentation/pages/tools/favicon_generator_page.dart';
import '../presentation/pages/tools/math_root_calculator_page.dart';
import '../presentation/pages/tools/number_converter_page.dart';
import '../presentation/pages/tools/tech_quote_generator_page.dart';
import '../presentation/pages/ebook_detail_page.dart';

class AppRouter {
  static final parentNavigatorKey = GlobalKey<NavigatorState>();
  static final homeNavigatorKey = GlobalKey<NavigatorState>();
  static final learnNavigatorKey = GlobalKey<NavigatorState>();
  static final labNavigatorKey = GlobalKey<NavigatorState>();
  static final gamesNavigatorKey = GlobalKey<NavigatorState>();
  static final profileNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: parentNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => BottomNavWrapper(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(navigatorKey: homeNavigatorKey, routes: [GoRoute(path: '/home', builder: (context, state) => const HomePage())]),
          StatefulShellBranch(navigatorKey: learnNavigatorKey, routes: [GoRoute(path: '/learn', builder: (context, state) => const LearnPage())]),
          StatefulShellBranch(navigatorKey: labNavigatorKey, routes: [GoRoute(path: '/lab', builder: (context, state) => const LabPage())]),
          StatefulShellBranch(navigatorKey: gamesNavigatorKey, routes: [GoRoute(path: '/games', builder: (context, state) => const GamesPage())]),
          StatefulShellBranch(navigatorKey: profileNavigatorKey, routes: [GoRoute(path: '/profile', builder: (context, state) => const ProfilePage())]),
        ],
      ),

      // Global Routes (Sub-pages)
      _buildRoute('/ai-mentor', const AiMentorPage()),
      _buildRoute('/automation', const AutomationPage()),
      _buildRoute('/cloud', const CloudPage()),
      _buildRoute('/blockchain', const BlockchainPage()),
      _buildRoute('/networking', const NetworkingPage()),
      _buildRoute('/iot', const IotPage()),
      _buildRoute('/robotics', const RoboticsPage()),
      _buildRoute('/kali-linux', const KaliLinuxPage()),
      _buildRoute('/cybersecurity-tools', const CybersecurityToolsPage()),
      _buildRoute('/projects', const ProjectsPage()),
      _buildRoute('/certificates', const CertificatesPage()),
      _buildRoute('/daily-challenge', const DailyChallengePage()),
      _buildRoute('/streak', const StreakCalendarPage()),
      _buildRoute('/learning-path', const LearningPathPage()),
      _buildRoute('/ebooks', const EbooksPage()),
      _buildRoute('/podcasts', const PodcastsPage()),
      _buildRoute('/news', const NewsPage()),
      _buildRoute('/jobs', const JobsPage()),
      _buildRoute('/freelancing', const FreelancingPage()),
      _buildRoute('/settings', const SettingsPage()),
      _buildRoute('/help', const HelpPage()),
      _buildRoute('/privacy', const PrivacyPage()),
      _buildRoute('/terms', const TermsPage()),
      _buildRoute('/shop', const ShopPage()),
      _buildRoute('/community', const CommunityPage()),
      _buildRoute('/subscription', const SubscriptionPage()),
      _buildRoute('/about', const AboutPage()),
      _buildRoute('/add-job', const AddJobPage()),
      GoRoute(
        path: '/job-detail',
        builder: (context, state) => JobDetailPage(jobId: state.extra as String),
      ),
      _buildRoute('/admin-panel', const AdminPanelPage()),
      _buildRoute('/admin-verify', const AdminVerifyPage()),
      _buildRoute('/earn-coins', const EarnCoinsPage()),
      _buildRoute('/landing', const LandingPage()),
      _buildRoute('/library', const LibraryPage()),
      
      // Games
      _buildRoute('/games/duel', const CodeDuelPage()),
      _buildRoute('/games/missing-piece', const MissingPiecePage()),
      _buildRoute('/games/castle', const CodeCastlePage()),
      _buildRoute('/games/hangman', const HangmanPage()),
      _buildRoute('/games/memory', const MemoryGamePage()),
      _buildRoute('/leaderboard', const LeaderboardPage()),

      // Education Routes
      GoRoute(
        path: '/course/:courseId',
        builder: (context, state) => CoursePage(courseId: state.pathParameters['courseId']!),
      ),
      GoRoute(
        path: '/lesson-detail',
        builder: (context, state) => LessonDetailPage(lessonId: state.extra as String),
      ),
      GoRoute(
        path: '/exercise',
        builder: (context, state) => ExercisePage(lessonId: state.extra as String),
      ),
      GoRoute(
        path: '/quiz',
        builder: (context, state) => QuizPage(lessonId: state.extra as String),
      ),
      GoRoute(
        path: '/phase-quiz',
        builder: (context, state) => PhaseQuizPage(quizId: state.extra as String),
      ),
      GoRoute(
        path: '/final-exam',
        builder: (context, state) {
          final extra = state.extra as Map<String, String>;
          return FinalExamPage(courseId: extra['courseId']!, courseName: extra['courseName']!);
        },
      ),
      GoRoute(
        path: '/code-lab',
        builder: (context, state) {
          final extra = state.extra as Map<String, String>?;
          return CodeLabPage(
            initialCode: extra?['code'],
            initialLanguage: extra?['language'],
          );
        },
      ),

      // Tools Routes
      _buildRoute('/tools/unit-converter', const UnitConverterPage()),
      _buildRoute('/tools/password-generator', const PasswordGeneratorPage()),
      _buildRoute('/tools/percentage-calculator', const PercentageCalculatorPage()),
      _buildRoute('/tools/bmi-calculator', const BMICalculatorPage()),
      _buildRoute('/tools/age-calculator', const AgeCalculatorPage()),
      _buildRoute('/tools/pomodoro-timer', const PomodoroTimerPage()),
      _buildRoute('/tools/color-converter', const ColorConverterPage()),
      _buildRoute('/tools/password-strength', const PasswordStrengthPage()),
      _buildRoute('/tools/countdown', const CountdownPage()),
      _buildRoute('/tools/random-number', const RandomNumberPage()),
      _buildRoute('/tools/data-converter', const DataConverterPage()),
      _buildRoute('/tools/dns-lookup', const DnsLookupPage()),
      _buildRoute('/tools/ping-checker', const PingCheckerPage()),
      _buildRoute('/tools/qr-generator', const QrGeneratorPage()),
      _buildRoute('/tools/url-shortener', const UrlShortenerPage()),
      _buildRoute('/tools/fake-data-generator', const FakeDataGeneratorPage()),
      _buildRoute('/tools/code-line-counter', const CodeLineCounterPage()),
      _buildRoute('/tools/case-converter', const CaseConverterPage()),
      _buildRoute('/tools/regex-tester', const RegexTesterPage()),
      _buildRoute('/tools/download-time-calculator', const DownloadTimeCalculatorPage()),
      _buildRoute('/tools/base64', const Base64ConverterPage()),
      _buildRoute('/tools/hash-generator', const HashGeneratorPage()),
      _buildRoute('/tools/ip-lookup', const IpLookupPage()),
      _buildRoute('/tools/subnet-calculator', const SubnetCalculatorPage()),
      _buildRoute('/tools/date-difference', const DateDifferencePage()),
      _buildRoute('/tools/currency-converter', const CurrencyConverterPage()),
      _buildRoute('/tools/calorie-calculator', const CalorieCalculatorPage()),
      _buildRoute('/tools/loan-calculator', const LoanCalculatorPage()),
      _buildRoute('/tools/savings-calculator', const SavingsCalculatorPage()),
      _buildRoute('/tools/timezone-converter', const TimezoneConverterPage()),
      _buildRoute('/tools/json-formatter', const JsonFormatterPage()),
      _buildRoute('/tools/variable-name-generator', const VariableNameGeneratorPage()),
      _buildRoute('/tools/browser-compatibility', const BrowserCompatibilityPage()),
      _buildRoute('/tools/markdown-editor', const MarkdownEditorPage()),
      _buildRoute('/tools/robots-generator', const RobotsGeneratorPage()),
      _buildRoute('/tools/sitemap-generator', const SitemapGeneratorPage()),
      _buildRoute('/tools/pagespeed-simulator', const PageSpeedSimulatorPage()),
      _buildRoute('/tools/freelance-earnings', const FreelanceEarningsPage()),
      _buildRoute('/tools/tax-calculator', const TaxCalculatorPage()),
      _buildRoute('/tools/email-signature', const EmailSignaturePage()),
      _buildRoute('/tools/html-formatter', const HtmlFormatterPage()),
      _buildRoute('/tools/css-formatter', const CssFormatterPage()),
      _buildRoute('/tools/css-gradient', const CssGradientGeneratorPage()),
      _buildRoute('/tools/box-shadow', const BoxShadowGeneratorPage()),
      _buildRoute('/tools/border-radius', const BorderRadiusGeneratorPage()),
      _buildRoute('/tools/image-to-base64', const ImageToBase64Page()),
      _buildRoute('/tools/favicon-generator', const FaviconGeneratorPage()),
      _buildRoute('/tools/math-root', const MathRootCalculatorPage()),
      _buildRoute('/tools/number-converter', const NumberConverterPage()),
      _buildRoute('/tools/tech-quotes', const TechQuoteGeneratorPage()),
      _buildRoute('/ebooks', const EbooksPage()),
      GoRoute(
        path: '/ebook-detail',
        builder: (context, state) => EbookDetailPage(bookId: state.extra as String),
      ),
    ],
  );

  static GoRoute _buildRoute(String path, Widget page) {
    return GoRoute(
      path: path,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
