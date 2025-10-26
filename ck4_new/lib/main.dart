import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'database/app_database.dart';
import 'package:intl/intl.dart'; // để format ngày giờ
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final db = AppDatabase();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Drift Product Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: ProductPage(db: db),
    );
  }
}
// ======================= UI PAGE ===========================
class ProductPage extends StatefulWidget {
  final AppDatabase db;
  const ProductPage({super.key, required this.db});
  @override
  State<ProductPage> createState() => _ProductPageState();
}
class _ProductPageState extends State<ProductPage> {
  late Future<List<Product>> _productList;
  @override
  void initState() {
    super.initState();
    _refresh();
  }
  void _refresh() {
    _productList = widget.db.getAllProducts();
    setState(() {});
  }
  // ======= FORM THÊM SẢN PHẨM =======
  void _showAddDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime dateAdded = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: const Text("Thêm sản phẩm"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Tên sản phẩm"),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Giá (VNĐ)"),
                ),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Số lượng"),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Mô tả"),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text("Ngày nhập: "),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(dateAdded)),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dateAdded,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            dateAdded = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              dateAdded.hour,
                              dateAdded.minute,
                            );
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text) ?? 0;
                final quantity = int.tryParse(quantityController.text) ?? 0;
                final desc = descriptionController.text.trim();

                if (name.isEmpty || price <= 0 || quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Vui lòng nhập thông tin hợp lệ")),
                  );
                  return;
                }
                //Khi nhấn nút "Thêm", chèn bản ghi mới
                await widget.db.insertProduct(
                  ProductsCompanion(
                    name: Value(name),
                    price: Value(price),
                    quantity: Value(quantity),
                    description: Value(desc),
                    dateAdded: Value(dateAdded),
                  ),
                );

                if (context.mounted) Navigator.pop(context);
                _refresh();
              },
              child: const Text("Thêm"),
            ),
          ],
        );
      }),
    );
  }
  // ======= FORM CHỈNH SỬA SẢN PHẨM =======
  void _showEditDialog(Product product) {
    final nameController = TextEditingController(text: product.name);
    final priceController = TextEditingController(text: product.price.toString());
    final quantityController = TextEditingController(text: product.quantity.toString());
    final descriptionController = TextEditingController(text: product.description ?? '');
    DateTime dateAdded = product.dateAdded;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: const Text("Chỉnh sửa sản phẩm"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Tên sản phẩm"),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Giá (VNĐ)"),
                ),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Số lượng"),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Mô tả"),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text("Ngày nhập: "),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(dateAdded)),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dateAdded,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            dateAdded = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              dateAdded.hour,
                              dateAdded.minute,
                            );
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text) ?? 0;
                final quantity = int.tryParse(quantityController.text) ?? 0;
                final desc = descriptionController.text.trim();

                if (name.isEmpty || price <= 0 || quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Vui lòng nhập thông tin hợp lệ")),
                  );
                  return;
                }
                //Nhấn nút "Lưu",cập nhật dữ liệu
                final updated = product.copyWith(
                  name: name,
                  price: price,
                  quantity: quantity,
                  description: Value(desc),
                  dateAdded: dateAdded,
                );
                await widget.db.updateProduct(updated);

                if (context.mounted) Navigator.pop(context);
                _refresh();
              },
              child: const Text("Lưu"),
            ),
          ],
        );
      }),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quản lý sản phẩm (Drift ORM)")),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Product>>(
        future: _productList,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data!;
          if (products.isEmpty) {
            return const Center(child: Text("Chưa có sản phẩm"));
          }
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(p.dateAdded);
              return ListTile(
                title: Text("${p.name} - ${p.price.toStringAsFixed(0)}₫"),
                subtitle: Text("SL: ${p.quantity} | ${p.description ?? ''}\nNgày nhập: $dateStr"),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditDialog(p),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await widget.db.deleteProduct(p.id);
                        _refresh();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
