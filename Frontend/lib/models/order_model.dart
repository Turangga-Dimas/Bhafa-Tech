import 'product_model.dart';

class OrderItemModel {
  final int id;
  final int orderId;
  final int productId;
  final int quantity;
  final double price;
  final String sellerStatus;
  final ProductModel? product;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.sellerStatus = 'pending',
    this.product,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      orderId: json['order_id'] is int ? json['order_id'] : int.tryParse(json['order_id']?.toString() ?? '0') ?? 0,
      productId: json['product_id'] is int ? json['product_id'] : int.tryParse(json['product_id']?.toString() ?? '0') ?? 0,
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      price: json['price'] != null ? double.tryParse(json['price'].toString()) ?? 0.0 : 0.0,
      sellerStatus: json['seller_status'] ?? 'pending',
      product: json['product'] != null ? ProductModel.fromJson(json['product']) : null,
    );
  }
}

class OrderModel {
  final int id;
  final int userId;
  final String invoiceNumber;
  final double totalPrice;
  final double shippingCost;
  final double grandTotal;
  final String shippingAddress;
  final String paymentMethod;
  final String status;
  final String createdAt;
  final String? customerName;
  final String? customerPhone;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.invoiceNumber,
    required this.totalPrice,
    required this.shippingCost,
    required this.grandTotal,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? json['user'] as Map : null;
    List<OrderItemModel> itemList = [];
    if (json['items'] != null && json['items'] is List) {
      itemList = (json['items'] as List)
          .map((i) => OrderItemModel.fromJson(i))
          .toList();
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      invoiceNumber: json['invoice_number'] ?? '',
      totalPrice: json['total_price'] != null ? double.tryParse(json['total_price'].toString()) ?? 0.0 : 0.0,
      shippingCost: json['shipping_cost'] != null ? double.tryParse(json['shipping_cost'].toString()) ?? 0.0 : 0.0,
      grandTotal: json['grand_total'] != null ? double.tryParse(json['grand_total'].toString()) ?? 0.0 : 0.0,
      shippingAddress: json['shipping_address'] ?? '',
      paymentMethod: json['payment_method'] ?? 'COD',
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] ?? '',
      customerName: user?['name'],
      customerPhone: user?['phone'],
      items: itemList,
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'paid':
        return 'Dibayar';
      case 'processing':
        return 'Diproses Penjual';
      case 'shipped':
        return 'Sedang Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}
