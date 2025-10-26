import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:intl/intl.dart';
import 'data/app_database.dart';

late AppDatabase db;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = AppDatabase();
  await AppDatabase.seedCategories(db);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Product Manager (Drift)',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const ProductManager(),
    );
  }
}

class ProductManager extends StatefulWidget {
  const ProductManager({super.key});
  @override
  State<ProductManager> createState() => _ProductManagerState();
}

class _ProductManagerState extends State<ProductManager> {
  List<Category> categories = [];
  List<ProductWithCategory> products = [];
  int filterCategory = 0;
  String searchText = "";

  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await db.getAllCategories();
    final prods = await db.getAllProductsWithCategory();
    setState(() {
      categories = cats;
      products = prods;
    });
  }
  Future<void> _applyFilters() async {
    final all = await db.getAllProductsWithCategory();
    setState(() {
      products = all.where((item) {
        final matchCat =
            filterCategory == 0 || item.product.categoryId == filterCategory;
        final matchSearch = item.product.name
            .toLowerCase()
            .contains(searchText.toLowerCase());
        return matchCat && matchSearch;
      }).toList();
    });
  }

  void _showForm({ProductWithCategory? item}) {
    if (item != null) {
      nameCtrl.text = item.product.name;
      priceCtrl.text = item.product.price.toString();
      qtyCtrl.text = item.product.quantity.toString();
      descCtrl.text = item.product.description ?? '';
      selectedCategoryId = item.product.categoryId;
    } else {
      nameCtrl.clear();
      priceCtrl.clear();
      qtyCtrl.clear();
      descCtrl.clear();
      selectedCategoryId = null;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giá'),
              ),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Số lượng'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Danh mục'),
                value: selectedCategoryId,
                items: categories
                    .map((c) =>
                    DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => selectedCategoryId = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (selectedCategoryId == null ||
                  nameCtrl.text.isEmpty ||
                  priceCtrl.text.isEmpty ||
                  qtyCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Điền đầy đủ thông tin!')));
                return;
              }

              final now =
              DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());

              if (item == null) {
                await db.insertProduct(ProductsCompanion.insert(
                  name: nameCtrl.text,
                  price: double.parse(priceCtrl.text),
                  quantity: int.parse(qtyCtrl.text),
                  description: Value(descCtrl.text),
                  categoryId: selectedCategoryId!,
                  createdAt: now,
                ));
              } else {
                await db.updateProductData(
                  item.product.copyWith(
                    name: nameCtrl.text,
                    price: double.parse(priceCtrl.text),
                    quantity: int.parse(qtyCtrl.text),
                    description: Value(descCtrl.text),
                    categoryId: selectedCategoryId!,
                    createdAt: now,
                  ),
                );
              }

              if (context.mounted) Navigator.pop(context);
              await _loadData();
            },
            child: Text(item == null ? 'Thêm' : 'Cập nhật'),
          ),
        ],
      ),
    );
  }

  void _delete(int id) async {
    await db.deleteProductById(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm (Drift ORM)'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'Tìm kiếm...'),
              onChanged: (v) {
                searchText = v;
                _applyFilters();
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filterCategory == 0,
                  onSelected: (_) {
                    setState(() => filterCategory = 0);
                    _applyFilters();
                  },
                ),
                ...categories.map((cat) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(cat.name),
                    selected: filterCategory == cat.id,
                    onSelected: (_) {
                      setState(() => filterCategory = cat.id!);
                      _applyFilters();
                    },
                  ),
                ))
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('Không có sản phẩm nào'))
                : ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(p.product.name,
                        style:
                        const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Danh mục: ${p.category.name}\nGiá: ${p.product.price} VNĐ\nSố lượng: ${p.product.quantity}\nNgày: ${p.product.createdAt}\nMô tả: ${p.product.description ?? ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.blue),
                            onPressed: () => _showForm(item: p)),
                        IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                _delete(p.product.id)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
