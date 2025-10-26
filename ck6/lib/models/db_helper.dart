// import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:path/path.dart' as p;
// import 'product_model.dart';
// import 'category_model.dart';
//
// class DBHelper {
//   static Database? _db;
//
//   static Future<Database> initDb() async {
//     sqfliteFfiInit();
//     databaseFactory = databaseFactoryFfi;
//
//     final dbPath = await databaseFactory.getDatabasesPath();
//     final path = p.join(dbPath, 'menu_products.db');
//
//     _db ??= await databaseFactory.openDatabase(
//       path,
//       options: OpenDatabaseOptions(
//         version: 1,
//         onCreate: (db, version) async {
//           // Bảng categories
//           await db.execute('''
//             CREATE TABLE categories (
//               id INTEGER PRIMARY KEY AUTOINCREMENT,
//               name TEXT NOT NULL
//             )
//           ''');
//
//           // Bảng products có quan hệ với categories
//           await db.execute('''
//             CREATE TABLE products (
//               id INTEGER PRIMARY KEY AUTOINCREMENT,
//               name TEXT NOT NULL,
//               price REAL NOT NULL,
//               quantity INTEGER NOT NULL,
//               description TEXT,
//               category_id INTEGER NOT NULL,
//               created_at TEXT NOT NULL,
//               FOREIGN KEY (category_id) REFERENCES categories (id)
//             )
//           ''');
//
//           // Thêm dữ liệu mẫu
//           for (final cat in Category.sampleCategories) {
//             await db.insert('categories', {'name': cat.name});
//           }
//         },
//       ),
//     );
//
//     return _db!;
//   }
//
//   // CATEGORY
//   static Future<List<Category>> getAllCategories() async {
//     final db = await initDb();
//     final data = await db.query('categories');
//     return data.map((e) => Category.fromMap(e)).toList();
//   }
//
//   // PRODUCT CRUD
//   static Future<void> insertProduct(Product product) async {
//     final db = await initDb();
//     await db.insert('products', product.toMap());
//   }
//
//   static Future<List<Product>> getAllProducts() async {
//     final db = await initDb();
//     final data = await db.query('products', orderBy: 'id DESC');
//     return data.map((e) => Product.fromMap(e)).toList();
//   }
//
//   static Future<void> updateProduct(Product product) async {
//     final db = await initDb();
//     await db.update('products', product.toMap(),
//         where: 'id = ?', whereArgs: [product.id]);
//   }
//
//   static Future<void> deleteProduct(int id) async {
//     final db = await initDb();
//     await db.delete('products', where: 'id = ?', whereArgs: [id]);
//   }
//
//   // Lấy sản phẩm kèm tên danh mục
//   static Future<List<Map<String, dynamic>>> getProductsWithCategory() async {
//     final db = await initDb();
//     return await db.rawQuery('''
//       SELECT p.*, c.name AS category_name
//       FROM products p
//       JOIN categories c ON p.category_id = c.id
//       ORDER BY p.id DESC
//     ''');
//   }
// }
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'product_model.dart';
import 'category_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _db;
  factory DBHelper() => _instance;
  DBHelper._internal();
  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }
  static Future<Database> _initDb() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dbPath = await databaseFactory.getDatabasesPath();
    final path = p.join(dbPath, 'menu_products.db');

    _db ??= await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          // Bảng categories
          await db.execute('''
            CREATE TABLE categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL
            )
          ''');
          // Bảng products có quan hệ với categories
          await db.execute('''
            CREATE TABLE products (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              price REAL NOT NULL,
              quantity INTEGER NOT NULL,
              description TEXT,
              category_id INTEGER NOT NULL,
              created_at TEXT NOT NULL,
              FOREIGN KEY (category_id) REFERENCES categories (id)
            )
          ''');
          // Thêm dữ liệu mẫu
          for (final cat in Category.sampleCategories) {
            await db.insert('categories', {'name': cat.name});
          }
        },
      ),
    );
    return _db!;
  }

  // CATEGORY
  static Future<List<Category>> getAllCategories()
  async {
    final db = await _instance.database;
    final data = await db.query('categories');
    return data.map((e) => Category.fromMap(e)).toList();
  }

  // PRODUCT CRUD
  static Future<void> insertProduct(Product product) async {
    final db = await _instance.database;
    await db.insert('products', product.toMap());
  }

  static Future<List<Product>> getAllProducts() async {
    final db = await _instance.database;
    final data = await db.query('products', orderBy: 'id DESC');
    return data.map((e) => Product.fromMap(e)).toList();
  }

  static Future<void> updateProduct(Product product) async {
    final db = await _instance.database;
    await db.update('products', product.toMap(),
        where: 'id = ?', whereArgs: [product.id]);
  }

  static Future<void> deleteProduct(int id) async {
    final db = await _instance.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // Lấy sản phẩm kèm tên danh mục
  static Future<List<Map<String,dynamic>>> getProductsWithCategory()
  async {
    final db = await _instance.database;
    return await db.rawQuery('''
      SELECT p.*, c.name AS category_name
      FROM products p
      JOIN categories c ON p.category_id = c.id
      ORDER BY p.id DESC
    ''');
  }
}
