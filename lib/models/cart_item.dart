class CartItem {
  final String productId;
  final int quantidade;

  const CartItem({required this.productId, required this.quantidade});

  CartItem copyWith({int? quantidade}) {
    return CartItem(
      productId: productId,
      quantidade: quantidade ?? this.quantidade,
    );
  }

  Map<String, dynamic> toMap() {
    return {'productId': productId, 'quantidade': quantidade};
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['productId']?.toString() ?? '',
      quantidade: (map['quantidade'] as num?)?.toInt() ?? 1,
    );
  }
}
