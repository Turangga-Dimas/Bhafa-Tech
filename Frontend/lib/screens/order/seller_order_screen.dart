import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/api_service.dart';
import '../../utils/currency_formatter.dart';

class SellerOrderScreen extends StatefulWidget {
  const SellerOrderScreen({super.key});

  @override
  State<SellerOrderScreen> createState() => _SellerOrderScreenState();
}

class _SellerOrderScreenState extends State<SellerOrderScreen> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final orders = await ApiService.getSellerOrders();
    if (mounted) {
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(int itemId, String status) async {
    final result = await ApiService.updateSellerOrderItemStatus(itemId, status);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Status pesanan diperbarui.'),
        backgroundColor: result['success'] == true
            ? Colors.teal
            : Colors.redAccent,
      ),
    );
    if (result['success'] == true) await _loadOrders();
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu diproses';
      case 'processing':
        return 'Sedang diproses';
      case 'shipped':
        return 'Sudah dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Widget _itemAction(OrderItemModel item) {
    final nextStatus = switch (item.sellerStatus) {
      'pending' => 'processing',
      'processing' => 'shipped',
      'shipped' => 'completed',
      _ => null,
    };
    final actionLabel = switch (item.sellerStatus) {
      'pending' => 'Proses pesanan',
      'processing' => 'Tandai dikirim',
      'shipped' => 'Selesaikan',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _statusLabel(item.sellerStatus),
          style: const TextStyle(
            color: Colors.teal,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (nextStatus != null && actionLabel != null) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => _updateStatus(item.id, nextStatus),
                child: Text(actionLabel),
              ),
              if (item.sellerStatus == 'pending' ||
                  item.sellerStatus == 'processing')
                TextButton(
                  onPressed: () => _updateStatus(item.id, 'cancelled'),
                  child: const Text(
                    'Batalkan',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _orderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.invoiceNumber,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text('Pembeli: ${order.customerName ?? 'Pembeli'}'),
            if (order.customerPhone?.isNotEmpty == true)
              Text('Telepon: ${order.customerPhone}'),
            const SizedBox(height: 8),
            Text(
              'Alamat: ${order.shippingAddress}',
              style: const TextStyle(color: Colors.black87),
            ),
            const Divider(height: 20),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product?.name ?? 'Produk',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${item.quantity} × ${CurrencyFormatter.formatRupiah(item.price)}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          _itemAction(item),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatRupiah(
                        item.price * item.quantity,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 8),
            Text('Pembayaran: ${order.paymentMethod}'),
            Text('Status pesanan: ${order.statusLabel}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Masuk'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _orders.isEmpty
          ? RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Center(child: Text('Belum ada pesanan untuk toko Anda.')),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _orders.length,
                itemBuilder: (context, index) => _orderCard(_orders[index]),
              ),
            ),
    );
  }
}
