class LessonData {
  final String id;
  final String title;
  final String description;
  final String? shortDescription;
  final int orderNumber;
  final int xpReward;
  bool isCompleted;
  bool isBookmarked;
  bool isDownloaded;
  bool hasNotes;

  LessonData({
    required this.id,
    required this.title,
    required this.description,
    this.shortDescription,
    required this.orderNumber,
    this.xpReward = 10,
    this.isCompleted = false,
    this.isBookmarked = false,
    this.isDownloaded = false,
    this.hasNotes = false,
  });
}
