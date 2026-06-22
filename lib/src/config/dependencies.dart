import 'package:get_it/get_it.dart';
import '../data/datasources/local/database_helper.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/achievement_repository.dart';
import '../data/repositories/shop_repository.dart';
import '../data/repositories/course_repository.dart';
import '../data/repositories/lesson_repository.dart';
import '../data/repositories/bookmark_repository.dart';
import '../data/repositories/notes_repository.dart';
import '../data/repositories/download_repository.dart';
import '../services/ad_service.dart';
import '../services/course_download_service.dart';
import '../services/security_service.dart';
import '../services/backup_service.dart';
import '../services/review_service.dart';
import '../services/certificate_service.dart';
import '../services/lesson_history_service.dart';

final sl = GetIt.instance;

const String kGitHubOwner = 'zorozakidz-stack';
const String kGitHubRepo = 'code-master-courses';

class DependencyInjection {
  static Future<void> init() async {
    sl.registerSingleton<UserRepository>(UserRepository());
    sl.registerSingleton<ProgressRepository>(ProgressRepository());
    sl.registerSingleton<AchievementRepository>(AchievementRepository());
    sl.registerSingleton<ShopRepository>(ShopRepository());
    sl.registerSingleton<CourseRepository>(CourseRepository());
    sl.registerSingleton<LessonRepository>(LessonRepository());
    sl.registerSingleton<BookmarkRepository>(BookmarkRepository());
    sl.registerSingleton<NotesRepository>(NotesRepository());
    sl.registerSingleton<DownloadRepository>(DownloadRepository());

    await DatabaseHelper.instance.database;
    CourseDownloadService.instance.configure(kGitHubOwner, kGitHubRepo);
    await AdService.instance.initialize();
    SecurityService.instance; // eager init
    BackupService.instance; // eager init
    ReviewService.instance; // eager init
    CertificateService.instance; // eager init
    LessonHistoryService.instance; // eager init
  }
}
