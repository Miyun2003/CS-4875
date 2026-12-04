import 'package:hive_flutter/hive_flutter.dart';

class ItemService {
  static final _box = Hive.box('itemsBox');

  // Get all saved items
  static List getItems() {
    final rawData = _box.get('saved_items', defaultValue: [
      {'name': 'Milk', 'category': 'Dairy', 'time': 'expires in 4 days', 'daysLeft': 4, 'date': '2026-12-07'},
      {'name': 'Strawberry', 'category': 'Produce', 'time': 'expires in 4 days', 'daysLeft': 4, 'date': '2026-12-07'},
      {'name': 'Lettuce', 'category': 'Produce', 'time': 'expires in 5 days', 'daysLeft': 5, 'date': '2026-12-08'},
    ]);
    return List.from(rawData.map((item) => Map<String, dynamic>.from(item)));
  }

  // Add a new item and save it to Hive
  static void addItem(Map<String, dynamic> newItem) {
    final currentItems = getItems();
    currentItems.insert(0, newItem);
    _box.put('saved_items', currentItems);
  }

  // Delete an item by index or name
  static void deleteItem(int index) {
    final currentItems = getItems();
    currentItems.removeAt(index);
    _box.put('saved_items', currentItems);
  }
}