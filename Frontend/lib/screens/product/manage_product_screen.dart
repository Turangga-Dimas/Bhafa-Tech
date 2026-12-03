import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/api_config.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../../utils/currency_formatter.dart';

class _ProductFormData {
  const _ProductFormData({
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.weight,
    this.imageFile,
  });

  final int categoryId;
  final String name;
  final String description;
  final double price;
  final int stock;
  final int weight;
  final XFile? imageFile;
}

class ManageProductScreen extends StatefulWidget {
  const ManageProductScreen({super.key});

  @override
  State<ManageProductScreen> createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen> {
  List<ProductModel> _myProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyProducts();
  }

  Future<void> _loadMyProducts() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getMyProducts();
    if (mounted) {
      setState(() {
        _myProducts = data;
        _isLoading = false;
      });
    }
  }

  void _showProductDialog({ProductModel? product}) async {
    final List<CategoryModel> categories = await ApiService.getCategories();
    if (!mounted) return;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori belum tersedia di server.')),
      );
      return;
    }

    final nameController = TextEditingController(text: product?.name ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    final stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );
    final weightController = TextEditingController(
      text: product?.weight.toString() ?? '200',
    );

    int selectedCatId = product != null &&
            categories.any((category) => category.id == product.categoryId)
        ? product.categoryId
        : categories.first.id;
    XFile? pickedImage;

    final formData = await showModalBottomSheet<_ProductFormData>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tambah atau Edit Produk',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Upload Gambar
                  Center(
                    child: GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (img != null) {
                          setModalState(() => pickedImage = img);
                        }
                      },
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: pickedImage != null
                            ? (kIsWeb
                                ? Image.network(pickedImage!.path, fit: BoxFit.cover)
                                : Image.file(File(pickedImage!.path), fit: BoxFit.cover))
                            : product?.image != null && product!.image!.isNotEmpty
                                ? Image.network(
                                    '${ApiConfig.uploadsUrl}/${product.image}',
                                    fit: BoxFit.cover,
                                  )
                                : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.add_a_photo, color: Colors.teal, size: 30),
                                  SizedBox(height: 4),
                                  Text('Pilih Foto', style: TextStyle(fontSize: 11, color: Colors.teal)),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Kategori Dropdown
                  DropdownButtonFormField<int>(
                    value: selectedCatId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Kategori Produk',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: categories.map((c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(
                          c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCatId = val);
                    },
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Produk',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi Produk',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Harga (Rp)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Stok (Pcs)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Berat Produk (gram)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 18),

                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.trim().isEmpty || priceController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nama dan harga wajib diisi!')),
                        );
                        return;
                      }

                      final price = double.tryParse(priceController.text.trim());
                      if (price == null || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Harga harus lebih dari 0.')),
                        );
                        return;
                      }

                      final stock = int.tryParse(stockController.text.trim());
                      if (stock == null || stock < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Stok harus berupa angka nol atau lebih.')),
                        );
                        return;
                      }

                      final weight = int.tryParse(weightController.text.trim());
                      if (weight == null || weight <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Berat harus berupa angka lebih dari 0.')),
                        );
                        return;
                      }

                      Navigator.pop(
                        ctx,
                        _ProductFormData(
                          categoryId: selectedCatId,
                          name: nameController.text.trim(),
                          description: descController.text.trim(),
                          price: price,
                          stock: stock,
                          weight: weight,
                          imageFile: pickedImage,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      product == null ? 'Simpan Produk Baru' : 'Simpan Perubahan',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    nameController.dispose();
    descController.dispose();
    priceController.dispose();
    stockController.dispose();
    weightController.dispose();

    if (formData == null || !mounted) return;

    setState(() => _isLoading = true);
    Map<String, dynamic> result;
    try {
      result = product == null
          ? await ApiService.addProduct(
              categoryId: formData.categoryId,
              name: formData.name,
              description: formData.description,
              price: formData.price,
              stock: formData.stock,
              weight: formData.weight,
              imageFile: formData.imageFile,
            )
          : await ApiService.updateProduct(
              id: product.id,
              categoryId: formData.categoryId,
              name: formData.name,
              description: formData.description,
              price: formData.price,
              stock: formData.stock,
              weight: formData.weight,
              imageFile: formData.imageFile,
            );

      if (result['success'] == true) {
        _myProducts = await ApiService.getMyProducts();
      }
    } catch (error) {
      result = {
        'success': false,
        'message': 'Gagal menyimpan produk: $error',
      };
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Status produk'),
        backgroundColor: result['success'] == true ? Colors.teal : Colors.red,
      ),
    );
  }

  void _deleteProduct(ProductModel product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ApiService.deleteProduct(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? 'Produk berhasil dihapus' : 'Gagal menghapus produk')),
        );
        _loadMyProducts();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Kelola Produk Bhafa Tech'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _myProducts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.inventory_2_outlined, size: 72, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('Toko Anda belum memiliki produk.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadMyProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _myProducts.length,
                    itemBuilder: (ctx, idx) {
                      final p = _myProducts[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.grey.shade200,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: p.image != null && p.image!.isNotEmpty
                                ? Image.network(
                                    '${ApiConfig.uploadsUrl}/${p.image}',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                                  )
                                : const Icon(Icons.shopping_bag, color: Colors.teal),
                          ),
                          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(CurrencyFormatter.formatRupiah(p.price), style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                              Text('Stok: ${p.stock} pcs • ${p.weight} gram', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.teal),
                                onPressed: () => _showProductDialog(product: p),
                                tooltip: 'Edit produk',
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _deleteProduct(p),
                                tooltip: 'Hapus produk',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
