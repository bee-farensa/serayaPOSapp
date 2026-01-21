import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/menu_data.dart';

class CartPage extends StatefulWidget {
  const CartPage({Key? key}) : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _isLoading = false;
  final _customerNameController =
      TextEditingController(); // Controller untuk nama

  double get totalPrice {
    return MenuData.cart.fold(
      0,
      (sum, item) => sum + (item.menu.price * item.quantity),
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose(); // Hapus controller saat halaman ditutup
    super.dispose();
  }

  Future<void> _processPayment() async {
    // Validasi keranjang kosong
    if (MenuData.cart.isEmpty) return;

    // Validasi nama pelanggan wajib diisi
    if (_customerNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tolong isi nama pelanggan dulu ya!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      List<Map<String, dynamic>> itemsData = MenuData.cart.map((item) {
        return {
          'name': item.menu.name,
          'quantity': item.quantity,
          'price': item.menu.price,
          'subtotal': item.menu.price * item.quantity,
          'category': item.menu.category,
        };
      }).toList();

      // SIMPAN KE FIREBASE (Termasuk Nama Pelanggan)
      await FirebaseFirestore.instance.collection('transactions').add({
        'customerName': _customerNameController.text.trim(),
        'items': itemsData,
        'totalPrice': totalPrice,
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        MenuData.cart.clear();
        _customerNameController.clear();
      });

      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: const Text(
          'Pembayaran Berhasil!\nData sudah masuk ke riwayat.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK', style: TextStyle(color: Color(0xFFC9A66B))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Keranjang Belanja',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=1200&q=80',
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.8),
              BlendMode.darken,
            ),
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: MenuData.cart.isEmpty
                  ? const Center(
                      child: Text(
                        "Keranjang kosong",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: MenuData.cart.length,
                      itemBuilder: (context, index) {
                        final item = MenuData.cart[index];
                        return ListTile(
                          title: Text(
                            item.menu.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            '${item.quantity} x Rp ${item.menu.price.toInt()}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: Text(
                            'Rp ${(item.menu.price * item.quantity).toInt()}',
                            style: const TextStyle(
                              color: Color(0xFFC9A66B),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _customerNameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Nama Pelanggan",
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(
                        Icons.person,
                        color: Color(0xFFC9A66B),
                      ),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.3),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFC9A66B)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      Text(
                        'Rp ${totalPrice.toInt()}',
                        style: const TextStyle(
                          color: Color(0xFFC9A66B),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (MenuData.cart.isEmpty || _isLoading)
                          ? null
                          : _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC9A66B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              'BAYAR SEKARANG',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
