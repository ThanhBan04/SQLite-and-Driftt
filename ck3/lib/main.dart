import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'db_helper.dart';
import 'product_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper().database; // đảm bảo DB sẵn sàng trước khi chạy app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQLite Product Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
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
  final descriptionController = TextEditingController();
  List<Product> products = [];
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  Future<void> _loadProducts() async {
    final data = await DBHelper.getAllProducts();
    setState(() => products = data);
  }

  Future<void> _addOrUpdateProduct([Product? product]) async {
    final name = nameController.text.trim();
    final priceText = priceController.text.trim();
    final quantityText = quantityController.text.trim();
    final desc = descriptionController.text.trim();

    // Kiểm tra lỗi tổng hợp
    final List<String> errors = [];
    if (name.isEmpty) errors.add(' Vui lòng nhập tên sản phẩm!');
    final price = double.tryParse(priceText);
    if (price == null || price <= 0) errors.add(' Giá sản phẩm không hợp lệ!');
    final quantity = int.tryParse(quantityText);
    if (quantity == null || quantity <= 0) errors.add(' Số lượng không hợp lệ!');

    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errors.join('\n'))),
      );
      return;
    }

    final now = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());
    final newProduct = Product(
      id: product?.id,
      name: name,
      price: price!,
      quantity: quantity!,
      description: desc,
      createdAt: now,
    );
    if (product == null) {
      await DBHelper.insertProduct(newProduct);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(' Đã thêm sản phẩm mới!')),
      );
    } else {
      await DBHelper.updateProduct(newProduct);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('️ Đã cập nhật sản phẩm!')),
      );
    }
    _clearFields();
    await _loadProducts();
  }//_addOrUpdateProduct

  void _deleteProduct(Product product) async {
    await DBHelper.deleteProduct(product.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(' Đã xóa sản phẩm')),
    );
    await _loadProducts();
  }

  void _clearFields() {
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    descriptionController.clear();
  }

  void _showForm({Product? product}) {
    if (product != null) {
      nameController.text = product.name;
      priceController.text = product.price.toString();
      quantityController.text = product.quantity.toString();
      descriptionController.text = product.description;
    } else {
      _clearFields();
    }
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? ' Thêm sản phẩm' : ' Sửa sản phẩm'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Giá (VNĐ)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Số lượng'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearFields();
            },
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addOrUpdateProduct(product);
            },
            child: Text(product == null ? 'Thêm' : 'Cập nhật'),
          ),
        ],
      ),
    ); //showDialog
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm (SQLite)'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: products.isEmpty
          ? const Center(child: Text('Chưa có sản phẩm nào'))
          : ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, i) {
          final p = products[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                'Giá: ${p.price.toStringAsFixed(0)} VNĐ\n'
                    'Số lượng: ${p.quantity}\n'
                    'Ngày: ${p.createdAt}\n'
                    'Mô tả: ${p.description}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showForm(product: p)),
                  IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteProduct(p)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

