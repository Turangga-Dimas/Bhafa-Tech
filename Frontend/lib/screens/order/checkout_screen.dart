import 'package:flutter/material.dart';
import '../../models/cart_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/currency_formatter.dart';
import 'order_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressController = TextEditingController();
  List<CartItemModel> _items = [];
  double _subtotal = 0.0;
  final double _shippingCost = 15000;
  String _paymentMethod = 'COD';
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCheckoutData();
  }

  Future<void> _loadCheckoutData() async {
    setState(() => _isLoading = true);
    final user = await AuthService.getCurrentUser();
    final cart = await ApiService.getCart();

    if (mounted) {
      setState(() {
        if (user?.address != null && user!.address!.isNotEmpty) {
          _addressController.text = user.address!;
        }
        _items = cart['items'] as List<CartItemModel>;
        _subtotal = cart['subtotal'] as double;
        _isLoading = false;
      });
    }
  }

  void _submitOrder() async {
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat pengiriman wajib diisi!')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final res = await ApiService.checkout(
      address: _addressController.text.trim(),
      paymentMethod: _paymentMethod,
      shippingCost: _shippingCost,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (res['success'] == true && res['order'] != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Pesanan Berhasil! 🎉'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Invoice: ${res['order'].invoiceNumber}'),
              const SizedBox(height: 8),
              const Text('Terima kasih telah mendukung produk UMKM lokal.'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx); // Close dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderId: res['order'].id),
                  ),
                );
              },
              child: const Text('Lihat Pesanan'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Checkout gagal!'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal = _subtotal + _shippingCost;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Checkout & Pembayaran'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Alamat Pengiriman
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.location_on, color: Colors.teal),
                              SizedBox(width: 8),
                              Text(
                                'Alamat Pengiriman',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _addressController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Masukkan nama jalan, RT/RW, kelurahan, kecamatan...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.all(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Ringkasan Item Belanja
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ringkasan Produk',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const Divider(),
                          ..._items.map((it) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${it.product?.name ?? "Produk"} (x${it.quantity})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.formatRupiah(it.subtotal),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Pilihan Metode Pembayaran
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Metode Pembayaran',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 6),
                          RadioListTile<String>(
                            title: const Text('COD (Bayar di Tempat)'),
                            subtitle: const Text('Bayar tunai saat kurir tiba di rumah'),
                            value: 'COD',
                            groupValue: _paymentMethod,
                            activeColor: Colors.teal,
                            onChanged: (val) => setState(() => _paymentMethod = val!),
                          ),
                          RadioListTile<String>(
                            title: const Text('QRIS UMKM'),
                            subtitle: const Text('Scan QRIS via Gopay, OVO, Dana, BCA Mobile'),
                            value: 'QRIS',
                            groupValue: _paymentMethod,
                            activeColor: Colors.teal,
                            onChanged: (val) => setState(() => _paymentMethod = val!),
                          ),
                          RadioListTile<String>(
                            title: const Text('Transfer Bank'),
                            subtitle: const Text('BCA / BRI / Mandiri Virtual Account'),
                            value: 'Transfer Bank',
                            groupValue: _paymentMethod,
                            activeColor: Colors.teal,
                            onChanged: (val) => setState(() => _paymentMethod = val!),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. Rincian Biaya
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rincian Biaya',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Subtotal Produk', style: TextStyle(color: Colors.grey)),
                              Text(CurrencyFormatter.formatRupiah(_subtotal)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ongkos Kirim Flat', style: TextStyle(color: Colors.grey)),
                              Text(CurrencyFormatter.formatRupiah(_shippingCost)),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Tagihan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              Text(
                                CurrencyFormatter.formatRupiah(grandTotal),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Bayar Sekarang',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
