class OrderSummary {
  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final int itemsCount;
  final double totalPrice;
  final DateTime createdAt;
  final DateTime? issuedAt;

  const OrderSummary({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.itemsCount,
    required this.totalPrice,
    required this.createdAt,
    this.issuedAt,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    id: json['id'] as int,
    number: json['number'] as String,
    status: json['status'] as String,
    statusLabel: json['status_label'] as String,
    itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
    totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0,
    createdAt: DateTime.parse(json['created_at'] as String),
    issuedAt: json['issued_at'] == null
        ? null
        : DateTime.parse(json['issued_at'] as String),
  );

  bool get isActive => status == 'new' || status == 'assembling' || status == 'ready';
  bool get isDelivered => status == 'issued';
}

class OrderDetail {
  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final String? comment;
  final DateTime createdAt;
  final DateTime? issuedAt;
  final List<OrderItemDetail> items;

  const OrderDetail({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.createdAt,
    required this.items,
    this.comment,
    this.issuedAt,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) => OrderDetail(
    id: json['id'] as int,
    number: json['number'] as String,
    status: json['status'] as String,
    statusLabel: json['status_label'] as String,
    comment: json['comment'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    issuedAt: json['issued_at'] == null
        ? null
        : DateTime.parse(json['issued_at'] as String),
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderItemDetail.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );

  double get totalPrice =>
      items.fold(0, (sum, i) => sum + i.priceSnapshot * i.requestedQuantity);
}

class OrderItemDetail {
  final int id;
  final int productId;
  final String productName;
  final String productSku;
  final String unitLabel;
  final double requestedQuantity;
  final double collectedQuantity;
  final double priceSnapshot;

  const OrderItemDetail({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.unitLabel,
    required this.requestedQuantity,
    required this.collectedQuantity,
    required this.priceSnapshot,
  });

  factory OrderItemDetail.fromJson(Map<String, dynamic> json) {
    final product = Map<String, dynamic>.from(json['product'] as Map);
    return OrderItemDetail(
      id: json['id'] as int,
      productId: product['id'] as int,
      productName: product['name'] as String,
      productSku: product['sku'] as String,
      unitLabel: product['unit_label'] as String,
      requestedQuantity: (json['requested_quantity'] as num).toDouble(),
      collectedQuantity: (json['collected_quantity'] as num).toDouble(),
      priceSnapshot: (json['price_snapshot'] as num).toDouble(),
    );
  }

  double get lineTotal => priceSnapshot * requestedQuantity;
}
