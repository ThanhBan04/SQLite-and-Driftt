
class Category {
  final int? id;
  final String name;
  Category({this.id, required this.name});
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'name': name};
    if (id != null) map['id'] = id;
    return map;
  }
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
    );
  }
  static List<Category> sampleCategories = [
    Category(id: 1, name: 'Food'),
    Category(id: 2, name: 'Drink'),
    Category(id: 3, name: 'Electronics'),
  ];
}
