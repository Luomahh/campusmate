class Announcement {
  final String id;
  final String title;
  final String content;
  final String platoon; // 'all' | '1' | '2' | '3' …
  final bool isPinned;
  final bool isUrgent;
  final DateTime timestamp;
  final String postedBy;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.platoon,
    this.isPinned = false,
    this.isUrgent = false,
    required this.timestamp,
    required this.postedBy,
  });

  Announcement copyWith({bool? isPinned, bool? isUrgent}) => Announcement(
        id: id,
        title: title,
        content: content,
        platoon: platoon,
        isPinned: isPinned ?? this.isPinned,
        isUrgent: isUrgent ?? this.isUrgent,
        timestamp: timestamp,
        postedBy: postedBy,
      );

  factory Announcement.fromJson(Map<String, dynamic> j) => Announcement(
        id: j['id'] as String,
        title: j['title'] as String,
        content: j['content'] as String,
        platoon: j['platoon'] as String,
        isPinned: j['isPinned'] as bool? ?? false,
        isUrgent: j['isUrgent'] as bool? ?? false,
        timestamp: DateTime.parse(j['timestamp'] as String),
        postedBy: j['postedBy'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'platoon': platoon,
        'isPinned': isPinned,
        'isUrgent': isUrgent,
        'timestamp': timestamp.toIso8601String(),
        'postedBy': postedBy,
      };
}
