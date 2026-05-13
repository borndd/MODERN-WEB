class Product {
  final int id;
  final String sku;
  final String name;
  final String? description;
  final String? category;
  final String unit;
  final String unitLabel;
  final double stock;
  final double price;
  final bool isImported;
  final String? countryCode;
  final String? imageUrl;
  final String? servingTips;
  final List<int> pairingIds;

  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.unit,
    required this.unitLabel,
    required this.stock,
    required this.price,
    required this.isImported,
    this.description,
    this.category,
    this.countryCode,
    this.imageUrl,
    this.servingTips,
    this.pairingIds = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        sku: json['sku'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        category: json['category'] as String?,
        unit: json['unit'] as String,
        unitLabel: json['unit_label'] as String,
        stock: (json['stock'] as num).toDouble(),
        price: (json['price'] as num).toDouble(),
        isImported: (json['is_imported'] as bool?) ?? false,
        countryCode: json['country_code'] as String?,
        imageUrl: json['image_url'] as String?,
        servingTips: json['serving_tips'] as String?,
        pairingIds: (json['pairing_ids'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            const [],
      );
}
