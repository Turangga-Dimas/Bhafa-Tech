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
  String _qrisProvider = 'GoPay';
  String _bank = 'BCA';
  bool _isLoading = true;
  bool _isSubmitting = false;

  String get _selectedPaymentLabel {
    if (_paymentMethod == 'QRIS') return 'QRIS - $_qrisProvider';
    if (_paymentMethod == 'Transfer Bank') return 'Transfer Bank - $_bank';
    return 'COD';
  }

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
      paymentMethod: _selectedPaymentLabel,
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
              const Text('Terima kasih telah berbelanja di Bhafa Tech.'),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Metode Pembayaran',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          RadioGroup<String>(
                            groupValue: _paymentMethod,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _paymentMethod = value);
                              }
                            },
                            child: Column(
                              children: [
                                RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  secondary: const _PaymentBrandBadge(
                                    label: 'COD',
                                    color: Colors.teal,
                                    icon: Icons.payments_outlined,
                                  ),
                                  title: const Text('COD (Bayar di Tempat)'),
                                  subtitle: const Text(
                                    'Bayar tunai saat kurir tiba di rumah',
                                  ),
                                  value: 'COD',
                                  activeColor: Colors.teal,
                                ),
                                RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  secondary: const _PaymentBrandBadge(
                                    label: 'QRIS',
                                    color: Color(0xFF009B72),
                                    icon: Icons.qr_code_2,
                                  ),
                                  title: const Text('QRIS'),
                                  subtitle: const Text(
                                    'Bayar dengan aplikasi pilihanmu',
                                  ),
                                  value: 'QRIS',
                                  activeColor: Colors.teal,
                                ),
                                if (_paymentMethod == 'QRIS')
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 58,
                                      right: 8,
                                      bottom: 12,
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _qrisProvider,
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        labelText: 'Bayar QRIS melalui',
                                        border: OutlineInputBorder(),
                                        isDense: true,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'GoPay',
                                          child: _PaymentDropdownItem(
                                            label: 'GoPay',
                                            badge: 'G',
                                            color: Color(0xFF00AED6),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'OVO',
                                          child: _PaymentDropdownItem(
                                            label: 'OVO',
                                            badge: 'OVO',
                                            color: Color(0xFF4C3494),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'DANA',
                                          child: _PaymentDropdownItem(
                                            label: 'DANA',
                                            badge: 'D',
                                            color: Color(0xFF118EEA),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'ShopeePay',
                                          child: _PaymentDropdownItem(
                                            label: 'ShopeePay',
                                            badge: 'S',
                                            color: Color(0xFFEE4D2D),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'LinkAja',
                                          child: _PaymentDropdownItem(
                                            label: 'LinkAja',
                                            badge: 'LA',
                                            color: Color(0xFFE3212C),
                                          ),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _qrisProvider = value);
                                        }
                                      },
                                    ),
                                  ),
                                RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  secondary: const _PaymentBrandBadge(
                                    label: 'BANK',
                                    color: Color(0xFF174A8B),
                                    icon: Icons.account_balance,
                                  ),
                                  title: const Text('Transfer Bank'),
                                  subtitle: const Text(
                                    'Pilih bank tujuan transfer',
                                  ),
                                  value: 'Transfer Bank',
                                  activeColor: Colors.teal,
                                ),
                                if (_paymentMethod == 'Transfer Bank')
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 58,
                                      right: 8,
                                      bottom: 12,
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _bank,
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        labelText: 'Pilih bank',
                                        border: OutlineInputBorder(),
                                        isDense: true,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'BCA',
                                          child: _PaymentDropdownItem(
                                            label: 'BCA',
                                            badge: 'BCA',
                                            color: Color(0xFF005BAC),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'BRI',
                                          child: _PaymentDropdownItem(
                                            label: 'BRI',
                                            badge: 'BRI',
                                            color: Color(0xFF00529C),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'BNI',
                                          child: _PaymentDropdownItem(
                                            label: 'BNI',
                                            badge: 'BNI',
                                            color: Color(0xFFF15A24),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Mandiri',
                                          child: _PaymentDropdownItem(
                                            label: 'Mandiri',
                                            badge: 'M',
                                            color: Color(0xFF003B71),
                                          ),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _bank = value);
                                        }
                                      },
                                    ),
                                  ),
                              ],
                            ),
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

class _PaymentBrandBadge extends StatelessWidget {
  const _PaymentBrandBadge({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: icon == null
          ? Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 17),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PaymentDropdownItem extends StatelessWidget {
  const _PaymentDropdownItem({
    required this.label,
    required this.badge,
    required this.color,
  });

  final String label;
  final String badge;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PaymentBrandBadge(label: badge, color: color),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}
