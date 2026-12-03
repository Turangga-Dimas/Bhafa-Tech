class ProductModel {
  final int id;
  final int userId;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final int weight;
  final String? image;
  final String? sellerStoreName;
  final bool sellerStoreOpen;
  final String? categoryName;

  ProductModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    required this.weight,
    this.image,
    this.sellerStoreName,
    this.sellerStoreOpen = true,
    this.categoryName,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String? store;
    var storeOpen = true;
    if (json['seller'] != null && json['seller'] is Map) {
      store = json['seller']['store_name'] ?? json['seller']['name'];
      final value = json['seller']['is_store_open'];
      if (value != null) {
        storeOpen = value == true || value == 1 || value.toString() == '1';
      }
    }

    String? catName;
    if (json['category'] != null && json['category'] is Map) {
      catName = json['category']['name'];
    }

    return ProductModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      categoryId: json['category_id'] is int ? json['category_id'] : int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      price: json['price'] != null ? double.tryParse(json['price'].toString()) ?? 0.0 : 0.0,
      stock: json['stock'] is int ? json['stock'] : int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      weight: json['weight'] is int ? json['weight'] : int.tryParse(json['weight']?.toString() ?? '200') ?? 200,
      image: json['image'],
      sellerStoreName: store,
      sellerStoreOpen: storeOpen,
      categoryName: catName,
    );
  }
}
