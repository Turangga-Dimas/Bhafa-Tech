class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String role; // 'customer', 'umkm', 'admin'
  final String? storeName;
  final String? storeDescription;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    required this.role,
    this.storeName,
    this.storeDescription,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      role: json['role'] ?? 'customer',
      storeName: json['store_name'],
      storeDescription: json['store_description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'store_name': storeName,
      'store_description': storeDescription,
    };
  }

  bool get isUmkm => role == 'umkm' || role == 'admin';
}
