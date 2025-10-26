import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Products, Categories])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<List<Category>> getAllCategories() => select(categories).get();

  Future<List<ProductWithCategory>> getAllProductsWithCategory() async {
    final query = select(products).join([
      innerJoin(categories, categories.id.equalsExp(products.categoryId))
    ])
      ..orderBy([OrderingTerm.desc(products.id)]);
    final rows = await query.get();
    return rows.map((row) => ProductWithCategory(
      product: row.readTable(products),
      category: row.readTable(categories),
    )).toList();
  }
  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<int> insertProduct(ProductsCompanion entry) =>
      into(products).insert(entry);

  Future<bool> updateProductData(Product product) =>
      update(products).replace(product);

  Future<int> deleteProductById(int id) =>
      (delete(products)..where((tbl) => tbl.id.equals(id))).go();

  static Future<void> seedCategories(AppDatabase db) async {
    final count = await db.select(db.categories).get();
    if (count.isEmpty) {
      await db.batch((batch) {
        batch.insertAll(db.categories, [
          CategoriesCompanion.insert(name: 'Food'),
          CategoriesCompanion.insert(name: 'Drink'),
          CategoriesCompanion.insert(name: 'Electronics'),
        ]);
      });
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'menu_drift.db'));
    return NativeDatabase.createInBackground(file);
  });
}

class ProductWithCategory {
  final Product product;
  final Category category;
  ProductWithCategory({required this.product, required this.category});
}
