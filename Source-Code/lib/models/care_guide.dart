class CareGuide {
  const CareGuide({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
    required this.readMinutes,
    required this.iconKey,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final List<String> body;
  final int readMinutes;
  final String iconKey;
}
