class CartItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String unit;
  final String? imageUrl;
  final String farmerName;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.unit,
    this.imageUrl,
    required this.farmerName,
  });

  CartItem copyWith({
    String? productId,
    String? name,
    double? price,
    int? quantity,
    String? unit,
    String? imageUrl,
    String? farmerName,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      farmerName: farmerName ?? this.farmerName,
    );
  }
}
