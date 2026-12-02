enum MarketCategory {
  food('Food & Drinks', '🍔'),
  electronics('Electronics', '📱'),
  clothing('Clothing', '👕'),
  services('Services', '🔧'),
  books('Books & Notes', '📚'),
  other('Other', '📦');

  final String label;
  final String emoji;
  const MarketCategory(this.label, this.emoji);
}

class MarketListing {
  final String id;
  final String title;
  final String description;
  final double price;
  final MarketCategory category;
  final String contact;
  final String sellerName;
  final DateTime createdAt;
  final bool isAvailable;

  const MarketListing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.contact,
    required this.sellerName,
    required this.createdAt,
    this.isAvailable = true,
  });

  factory MarketListing.fromJson(Map<String, dynamic> j) => MarketListing(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        price: (j['price'] as num).toDouble(),
        category: MarketCategory.values.firstWhere(
          (e) => e.name == j['category'],
          orElse: () => MarketCategory.other,
        ),
        contact: j['contact'] as String,
        sellerName: j['sellerName'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        isAvailable: j['isAvailable'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'category': category.name,
        'contact': contact,
        'sellerName': sellerName,
        'createdAt': createdAt.toIso8601String(),
        'isAvailable': isAvailable,
      };

  MarketListing copyWith({bool? isAvailable}) => MarketListing(
        id: id,
        title: title,
        description: description,
        price: price,
        category: category,
        contact: contact,
        sellerName: sellerName,
        createdAt: createdAt,
        isAvailable: isAvailable ?? this.isAvailable,
      );
}
