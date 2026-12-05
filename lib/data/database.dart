import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'meal_storage.db');
    _db = await openDatabase(path, version: 1, onCreate: (d, version) async {
      await d.execute('''
        CREATE TABLE inventory(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          category TEXT NOT NULL DEFAULT 'Other',
          quantity INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await d.execute('''
        CREATE TABLE meals(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          meal_date TEXT NOT NULL,
          meal_type TEXT NOT NULL,
          item_name TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
      await d.execute('''
        CREATE TABLE stock_history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          item_name TEXT NOT NULL,
          change_amount INTEGER NOT NULL,
          reason TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
      await d.execute('''
        CREATE TABLE selector_history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          meal_date TEXT NOT NULL,
          meal_type TEXT NOT NULL,
          selected_meal TEXT NOT NULL
        )
      ''');
      await d.execute('''
        CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)
      ''');
      await d.insert('settings', {'key':'daily_average','value':'10'});
    });
    return _db!;
  }

  Future<List<Map<String, Object?>>> inventory() async =>
      (await db).query('inventory', orderBy: 'name COLLATE NOCASE');
  Future<int> saveItem({int? id, required String name, required String category,
      required int quantity}) async {
    final d = await db;
    return d.transaction((txn) async {
      if (id == null) {
        final newId = await txn.insert('inventory',
          {'name':name,'category':category,'quantity':quantity});
        await txn.insert('stock_history', {
          'item_name':name,'change_amount':quantity,'reason':'Initial stock',
          'created_at':DateTime.now().toIso8601String()});
        return newId;
      }
      final old = (await txn.query('inventory', where:'id=?', whereArgs:[id])).first;
      final delta = quantity - (old['quantity'] as int);
      await txn.update('inventory',
        {'name':name,'category':category,'quantity':quantity},
        where:'id=?', whereArgs:[id]);
      if (delta != 0) await txn.insert('stock_history', {
        'item_name':name,'change_amount':delta,'reason':'Stock edited',
        'created_at':DateTime.now().toIso8601String()});
      return id;
    });
  }

  Future<void> deleteItem(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      final rows = await txn.query('inventory', where:'id=?', whereArgs:[id]);
      if (rows.isNotEmpty) {
        await txn.insert('stock_history', {
          'item_name':rows.first['name'],'change_amount':-(rows.first['quantity'] as int),
          'reason':'Item deleted','created_at':DateTime.now().toIso8601String()});
      }
      await txn.delete('inventory', where:'id=?', whereArgs:[id]);
    });
  }

  Future<List<Map<String,Object?>>> meals({String? date}) async {
    final d = await db;
    return d.query('meals', where: date == null ? null : 'meal_date=?',
      whereArgs: date == null ? null : [date],
      orderBy:'meal_date DESC, meal_type ASC, id DESC');
  }

  Future<void> saveMeal({int? id, required String date, required String type,
      required String item, required int quantity}) async {
    final d = await db;
    await d.transaction((txn) async {
      if (id != null) {
        final oldRows = await txn.query('meals', where:'id=?', whereArgs:[id]);
        if (oldRows.isNotEmpty) {
          final old = oldRows.first;
          await _changeStock(txn, old['item_name'] as String,
              old['quantity'] as int, 'Consumption edit reversal');
          await txn.delete('meals', where:'id=?', whereArgs:[id]);
        }
      }
      final inv = await txn.query('inventory', where:'name=?', whereArgs:[item]);
      if (inv.isEmpty) throw Exception('This item is not in inventory.');
      final available = inv.first['quantity'] as int;
      if (available < quantity) throw Exception('Not enough stock. Available: $available');
      await txn.update('inventory', {'quantity':available-quantity},
          where:'id=?', whereArgs:[inv.first['id']]);
      await txn.insert('stock_history', {
        'item_name':item,'change_amount':-quantity,'reason':'$type consumption',
        'created_at':DateTime.now().toIso8601String()});
      await txn.insert('meals', {
        'meal_date':date,'meal_type':type,'item_name':item,
        'quantity':quantity,'created_at':DateTime.now().toIso8601String()});
    });
  }

  Future<void> deleteMeal(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      final rows = await txn.query('meals', where:'id=?', whereArgs:[id]);
      if (rows.isEmpty) return;
      final row = rows.first;
      await _changeStock(txn, row['item_name'] as String,
          row['quantity'] as int, 'Consumption deleted / stock restored');
      await txn.delete('meals', where:'id=?', whereArgs:[id]);
    });
  }

  Future<void> _changeStock(Transaction txn, String item, int amount,
      String reason) async {
    final rows = await txn.query('inventory', where:'name=?', whereArgs:[item]);
    if (rows.isEmpty) return;
    final current = rows.first['quantity'] as int;
    await txn.update('inventory', {'quantity':current+amount},
        where:'id=?', whereArgs:[rows.first['id']]);
    await txn.insert('stock_history', {
      'item_name':item,'change_amount':amount,'reason':reason,
      'created_at':DateTime.now().toIso8601String()});
  }

  Future<int> totalStock() async {
    final rows = await (await db).rawQuery(
      'SELECT COALESCE(SUM(quantity),0) AS total FROM inventory');
    return (rows.first['total'] as int?) ?? 0;
  }
  Future<int> dailyAverage() async {
    final rows = await (await db).query('settings',
      where:'key=?',whereArgs:['daily_average']);
    return rows.isEmpty ? 10 : int.tryParse(rows.first['value'] as String) ?? 10;
  }
  Future<void> setDailyAverage(int value) async => (await db).insert(
    'settings', {'key':'daily_average','value':'$value'},
    conflictAlgorithm:ConflictAlgorithm.replace);

  Future<String?> getSetting(String key) async {
    final rows = await (await db).query('settings', where: 'key=?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async => (await db).insert(
    'settings', {'key': key, 'value': value},
    conflictAlgorithm: ConflictAlgorithm.replace);
  Future<List<Map<String,Object?>>> stockHistory() async =>
      (await db).query('stock_history',orderBy:'id DESC',limit:200);
}
