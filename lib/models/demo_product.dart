class DemoProduct {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String imageEmoji;
  final String? imageUrl;
  final String? businessName;
  final String? businessLogoUrl;
  final String category;
  final bool isBestseller;

  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.imageEmoji,
    this.imageUrl,
    this.businessName,
    this.businessLogoUrl,
    required this.category,
    this.isBestseller = false,
  });

  factory DemoProduct.fromJson(Map<String, dynamic> json) {
    return DemoProduct(
      id: json['id']?.toString() ?? 'prod_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? 'Producto',
      description: json['description']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      originalPrice: json['original_price'] != null ? double.tryParse(json['original_price'].toString()) : null,
      imageEmoji: json['image_emoji']?.toString() ?? '🍽️',
      imageUrl: json['image_url']?.toString(),
      businessName: json['business_name']?.toString(),
      businessLogoUrl: json['business_logo_url']?.toString(),
      category: json['category']?.toString() ?? 'General',
      isBestseller: json['is_bestseller'] == true || (json['stock'] != null && (json['stock'] as int) < 20),
    );
  }
}
