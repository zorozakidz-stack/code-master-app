import '../datasources/local/database_helper.dart';
import '../models/shop_item_model.dart';

class ShopRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ShopItemModel>> getPurchasedItems() async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      'shop_items',
      where: 'is_purchased = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => ShopItemModel.fromMap(maps[i]));
  }

  Future<void> purchaseItem(ShopItemModel item) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    await db.insert('shop_items', item.toMap());
  }

  Future<void> activateItem(String id, String itemType) async {
    final db = await _dbHelper.database;
    if (db == null) return;

    // Deactivate others of same type
    await db.update(
      'shop_items',
      {'is_active': 0},
      where: 'item_type = ?',
      whereArgs: [itemType],
    );
    // Activate this one
    await db.update(
      'shop_items',
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
