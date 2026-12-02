enum RantCategory {
  food('Food', '🍲'),
  parade('Parade', '👮'),
  officials('Officials', '😤'),
  accommodation('Accommodation', '🛏️'),
  boredom('Boredom', '😴'),
  network('Network', '📶'),
  other('Other', '💭');

  final String label;
  final String emoji;
  const RantCategory(this.label, this.emoji);
}

class Rant {
  final String id;
  final String content;
  final RantCategory category;
  final int upvotes;
  final DateTime createdAt;

  const Rant({
    required this.id,
    required this.content,
    required this.category,
    required this.upvotes,
    required this.createdAt,
  });

  Rant copyWith({int? upvotes}) => Rant(
        id: id,
        content: content,
        category: category,
        upvotes: upvotes ?? this.upvotes,
        createdAt: createdAt,
      );

  factory Rant.fromJson(Map<String, dynamic> j) => Rant(
        id: j['id'] as String,
        content: j['content'] as String,
        category: RantCategory.values.firstWhere(
          (e) => e.name == j['category'],
          orElse: () => RantCategory.other,
        ),
        upvotes: j['upvotes'] as int? ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'category': category.name,
        'upvotes': upvotes,
        'createdAt': createdAt.toIso8601String(),
      };
}
