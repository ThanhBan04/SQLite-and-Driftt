import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';
import 'product_table.dart';
part 'app_database.g.dart';
@DriftDatabase(tables: [Products])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  @override
  int get schemaVersion => 1;
  // Lấy toàn bộ sản phẩm
  Future<List<Product>> getAllProducts() => select(products).get();
  // Thêm sản phẩm
  Future<int> insertProduct(ProductsCompanion product) =>
      into(products).insert(product);
  // Xóa sản phẩm
  Future<int> deleteProduct(int id) =>
      (delete(products)..where((tbl) => tbl.id.equals(id))).go();
  // Cập nhật sản phẩm
  Future<bool> updateProduct(Product product) =>
      update(products).replace(product);
}
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'products.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
