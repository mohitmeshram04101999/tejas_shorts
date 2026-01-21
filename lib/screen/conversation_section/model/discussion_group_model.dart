class DiscussionGroup {
  final String id;
  final String title;
  final String description;
  final String? coverPath;
  final DateTime? endTime;
  final bool isCreatedByMe;

  DiscussionGroup({
    required this.id,
    required this.title,
    required this.description,
    this.coverPath,
    this.endTime,
    this.isCreatedByMe = false,
  });
}
