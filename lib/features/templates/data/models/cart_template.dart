class TemplateLine {
  final int productId;
  final double quantity;
  final String productName;
  final String unitLabel;
  final double priceSnapshot;

  const TemplateLine({
    required this.productId,
    required this.quantity,
    required this.productName,
    required this.unitLabel,
    required this.priceSnapshot,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'quantity': quantity,
        'product_name': productName,
        'unit_label': unitLabel,
        'price_snapshot': priceSnapshot,
      };

  factory TemplateLine.fromJson(Map<String, dynamic> json) => TemplateLine(
        productId: json['product_id'] as int,
        quantity: (json['quantity'] as num).toDouble(),
        productName: json['product_name'] as String,
        unitLabel: json['unit_label'] as String,
        priceSnapshot: (json['price_snapshot'] as num).toDouble(),
      );
}

class CartTemplate {
  final String id;
  final String name;
  final List<TemplateLine> lines;
  final DateTime createdAt;

  const CartTemplate({
    required this.id,
    required this.name,
    required this.lines,
    required this.createdAt,
  });

  int get itemsCount => lines.length;

  double get estimatedTotal =>
      lines.fold(0, (s, l) => s + l.priceSnapshot * l.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
        'lines': lines.map((l) => l.toJson()).toList(),
      };

  factory CartTemplate.fromJson(Map<String, dynamic> json) => CartTemplate(
        id: json['id'] as String,
        name: json['name'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        lines: (json['lines'] as List<dynamic>)
            .map((e) => TemplateLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
