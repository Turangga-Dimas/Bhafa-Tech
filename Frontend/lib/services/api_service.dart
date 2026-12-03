import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import 'auth_service.dart';

class ApiService {
  // Helper headers dengan auth token
  static Future<Map<String, String>> _getHeaders({bool isJson = true}) async {
    final token = await AuthService.getToken();
    final headers = <String, String>{};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ===================== KATEGORI =====================
  static Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/categories'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List)
              .map((c) => CategoryModel.fromJson(c))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error getCategories: $e');
    }
    return [];
  }

  static Future<Map<String, dynamic>> createCategory({
    required String name,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/categories'),
        headers: headers,
        body: jsonEncode({'name': name.trim()}),
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 201 && data['success'] == true,
        'message': data['message'] ?? 'Kategori gagal ditambahkan.',
      };
    } catch (error) {
      return {'success': false, 'message': 'Gagal menambahkan kategori: $error'};
    }
  }

  // ===================== PRODUK =====================
  static Future<List<ProductModel>> getProducts({String? search, int? categoryId}) async {
    try {
      String query = '';
      final params = <String>[];
      if (search != null && search.isNotEmpty) params.add('search=$search');
      if (categoryId != null) params.add('category_id=$categoryId');
      if (params.isNotEmpty) query = '?${params.join('&')}';

      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/products$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List)
              .map((p) => ProductModel.fromJson(p))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error getProducts: $e');
    }
    return [];
  }

  static Future<ProductModel?> getProductById(int id) async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/products/detail/$id'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return ProductModel.fromJson(data['data']);
        }
      }
    } catch (e) {
      debugPrint('Error getProductById: $e');
    }
    return null;
  }

  static Future<List<ProductModel>> getMyProducts() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/products/my-products'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List)
              .map((p) => ProductModel.fromJson(p))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error getMyProducts: $e');
    }
    return [];
  }

  static Future<Map<String, dynamic>> addProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    required int weight,
    XFile? imageFile,
  }) async {
    try {
      final token = await AuthService.getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/products'),
      );

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['weight'] = weight.toString();

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: imageFile.name,
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode == 201 && data['success'] == true,
        'message': data['message'] ?? 'Status ${response.statusCode}',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal menambahkan produk: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    required int weight,
    XFile? imageFile,
  }) async {
    try {
      final token = await AuthService.getToken();
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      );
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['weight'] = weight.toString();
      if (imageFile != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            await imageFile.readAsBytes(),
            filename: imageFile.name,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Status ${response.statusCode}',
      };
    } catch (error) {
      return {'success': false, 'message': 'Gagal memperbarui produk: $error'};
    }
  }

  static Future<bool> deleteProduct(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/products/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ===================== KERANJANG (CART) =====================
  static Future<Map<String, dynamic>> getCart() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/cart'), headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<CartItemModel> items = [];
        if (data['data'] is List) {
          items = (data['data'] as List).map((i) => CartItemModel.fromJson(i)).toList();
        }
        return {
          'items': items,
          'subtotal': (data['subtotal'] != null) ? double.tryParse(data['subtotal'].toString()) ?? 0.0 : 0.0,
          'total_items': data['total_items'] ?? items.length,
        };
      }
    } catch (e) {
      debugPrint('Error getCart: $e');
    }
    return {'items': <CartItemModel>[], 'subtotal': 0.0, 'total_items': 0};
  }

  static Future<Map<String, dynamic>> addToCart(int productId, int quantity) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/cart'),
        headers: headers,
        body: jsonEncode({'product_id': productId, 'quantity': quantity}),
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Berhasil ditambahkan ke keranjang',
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<bool> updateCart(int cartId, int quantity) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/cart/$cartId'),
        headers: headers,
        body: jsonEncode({'quantity': quantity}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> removeFromCart(int cartId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/cart/$cartId'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> clearCart() async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/cart'),
        headers: headers,
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Keranjang gagal dikosongkan.',
      };
    } catch (error) {
      return {'success': false, 'message': 'Gagal mengosongkan keranjang: $error'};
    }
  }

  // ===================== ORDERS & CHECKOUT =====================
  static Future<Map<String, dynamic>> checkout({
    required String address,
    required String paymentMethod,
    double shippingCost = 15000,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders/checkout'),
        headers: headers,
        body: jsonEncode({
          'shipping_address': address,
          'payment_method': paymentMethod,
          'shipping_cost': shippingCost,
        }),
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 201 && data['success'] == true,
        'message': data['message'] ?? 'Checkout berhasil diproses',
        'order': data['data'] != null ? OrderModel.fromJson(data['data']) : null,
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal checkout: $e'};
    }
  }

  static Future<List<OrderModel>> getMyOrders() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/orders/my-orders'), headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List).map((o) => OrderModel.fromJson(o)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error getMyOrders: $e');
    }
    return [];
  }

  static Future<List<OrderModel>> getSellerOrders() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/seller'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List)
              .map((order) => OrderModel.fromJson(order))
              .toList();
        }
      }
    } catch (error) {
      debugPrint('Error getSellerOrders: $error');
    }
    return [];
  }

  static Future<Map<String, dynamic>> updateSellerOrderItemStatus(
    int itemId,
    String status,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/orders/seller-items/$itemId/status'),
        headers: headers,
        body: jsonEncode({'status': status}),
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Gagal memperbarui status pesanan.',
      };
    } catch (error) {
      return {'success': false, 'message': 'Gagal memperbarui pesanan: $error'};
    }
  }

  static Future<OrderModel?> getOrderDetail(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/orders/$id'), headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        }
      }
    } catch (e) {
      debugPrint('Error getOrderDetail: $e');
    }
    return null;
  }

  static Future<bool> updateOrderStatus(int id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/orders/$id/status'),
        headers: headers,
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
