class ShopItemModel {
  final String id;
  final String userId;
  final String itemName;
  final String itemType;
  final bool isPurchased;
  final bool isActive;
  final String purchasedAt;

  ShopItemModel({
    required this.id,
    required this.userId,
    required this.itemName,
    required this.itemType,
    required this.isPurchased,
    required this.isActive,
    required this.purchasedAt,
  });

  factory ShopItemModel.fromMap(Map<String, dynamic> map) {
    return ShopItemModel(
      id: map['id'],
      userId: map['user_id'],
      itemName: map['item_name'],
      itemType: map['item_type'],
      isPurchased: map['is_purchased'] == 1,
      isActive: map['is_active'] == 1,
      purchasedAt: map['purchased_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'item_name': itemName,
      'item_type': itemType,
      'is_purchased': isPurchased ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'purchased_at': purchasedAt,
    };
  }

  ShopItemModel copyWith({
    String? id,
    String? userId,
    String? itemName,
    String? itemType,
    bool? isPurchased,
    bool? isActive,
    String? purchasedAt,
  }) {
    return ShopItemModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      itemName: itemName ?? this.itemName,
      itemType: itemType ?? this.itemType,
      isPurchased: isPurchased ?? this.isPurchased,
      isActive: isActive ?? this.isActive,
      purchasedAt: purchasedAt ?? this.purchasedAt,
    );
  }

  @override
  String toString() => 'ShopItemModel(name: $itemName, purchased: $isPurchased)';
}
