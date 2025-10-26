 import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/db_helper.dart';
import 'models/product_model.dart';
import 'models/category_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper().database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Product Menu SQLite (Relationship)',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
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
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final descController = TextEditingController();

  int? selectedCategory;
  List<Product> allProducts = [];
  List<Map<String, dynamic>> displayedProducts = [];
  List<Category> allCategories = [];
  String searchText = "";
  int filterCategory = 0; // 0 = All

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await DBHelper.getAllCategories();
    final products = await DBHelper.getProductsWithCategory();
    setState(() {
      allCategories = cats;
      displayedProducts = products;
    });
  }
  void _applyFilters() async {
    final dbData = await DBHelper.getProductsWithCategory();
    setState(() {
      displayedProducts = dbData.where((p) {
        final matchCategory =
        (filterCategory == 0 || p['category_id'] == filterCategory);
        final matchSearch = p['name']
            .toString()
            .toLowerCase()
            .contains(searchText.toLowerCase());
        return matchCategory && matchSearch;
      }).toList();
    });
  }
  void _showForm({Map<String, dynamic>? product}) {
    if (product != null) {
      nameController.text = product['name'];
      priceController.text = product['price'].toString();
      quantityController.text = product['quantity'].toString();
      descController.text = product['description'] ?? '';
      selectedCategory = product['category_id'];
    } else {
      nameController.clear();
      priceController.clear();
      quantityController.clear();
      descController.clear();
      selectedCategory = null;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên')),
              TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giá')),
              TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Số lượng')),
              TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Mô tả')),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Danh mục'),
                value: selectedCategory,
                items: allCategories
                    .map((c) =>
                    DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (value) => setState(() => selectedCategory = value),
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
              if (selectedCategory == null ||
                  nameController.text.isEmpty ||
                  priceController.text.isEmpty ||
                  quantityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Điền đầy đủ thông tin!')));
                return;
              }

              final now =
              DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());
              final productData = Product(
                id: product?['id'],
                name: nameController.text,
                price: double.parse(priceController.text),
                quantity: int.parse(quantityController.text),
                description: descController.text,
                categoryId: selectedCategory!,
                createdAt: now,
              );

              if (product == null) {
                await DBHelper.insertProduct(productData);
              } else {
                await DBHelper.updateProduct(productData);
              }

              if (context.mounted) Navigator.pop(context);
              await _loadData();
            },
            child: Text(product == null ? 'Thêm' : 'Cập nhật'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(int id) async {
    await DBHelper.deleteProduct(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm (SQLite Relationship)'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Ô tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm sản phẩm...',
              ),
              onChanged: (value) {
                searchText = value;
                _applyFilters();
              },
            ),
          ),
          // Thanh chọn danh mục
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filterCategory == 0,
                  onSelected: (_) {
                    setState(() {
                      filterCategory = 0;
                      _applyFilters();
                    });
                  },
                ),
                ...allCategories.map((cat) {
                  final selected = filterCategory == cat.id;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(cat.name),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          filterCategory = cat.id!;
                          _applyFilters();
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Danh sách sản phẩm
          Expanded(
            child: displayedProducts.isEmpty
                ? const Center(child: Text('Không có sản phẩm nào'))
                : ListView.builder(
              itemCount: displayedProducts.length,
              itemBuilder: (context, i) {
                final p = displayedProducts[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(p['name'],
                        style:
                        const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      'Danh mục: ${p['category_name']}\nGiá: ${p['price']} VNĐ\nSố lượng: ${p['quantity']}\nNgày: ${p['created_at']}\nMô tả: ${p['description']}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.blue),
                            onPressed: () => _showForm(product: p)),
                        IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () => _deleteProduct(p['id'])),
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
