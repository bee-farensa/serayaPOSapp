import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/menu_model.dart';
import '../data/menu_data.dart';
import 'add_menu_page.dart';
import 'cart_page.dart';
import 'transaction_history_page.dart';
import 'grafik_penjualan.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = 'All';

  // --- LOGIKA KERANJANG ---
  void addToCart(MenuItem menu) {
    setState(() {
      int index = MenuData.cart.indexWhere((item) => item.menu.id == menu.id);
      if (index != -1) {
        MenuData.cart[index].quantity++;
      } else {
        MenuData.cart.add(CartItem(menu: menu, quantity: 1));
      }
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (context.mounted) Navigator.of(context).pop();
        });
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFC9A66B)),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFFC9A66B), size: 40),
                  SizedBox(height: 10),
                  Text('Ditambahkan', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void removeFromCart(MenuItem menu) {
    setState(() {
      int index = MenuData.cart.indexWhere((item) => item.menu.id == menu.id);
      if (index != -1) {
        if (MenuData.cart[index].quantity > 1) {
          MenuData.cart[index].quantity--;
        } else {
          MenuData.cart.removeAt(index);
        }
      }
    });
  }

  // --- LOGIKA FIREBASE (EDIT/HAPUS) ---
  void _showOptionSheet(String docId, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.edit, color: Colors.blue),
            title: const Text(
              'Edit Menu',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              _showEditDialog(docId, data);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text(
              'Hapus Menu',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              _confirmDelete(docId, data['name']);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showEditDialog(String docId, Map<String, dynamic> currentData) {
    final nameController = TextEditingController(text: currentData['name']);
    final priceController = TextEditingController(
      text: currentData['price'].toString(),
    );
    // Ambil kategori saat ini dari data Firebase
    String selectedEditCategory = currentData['category'] ?? 'Coffee';

    // Daftar kategori yang tersedia (harus sama dengan yang ada di AddMenuPage)
    final List<String> categories = ['Coffee', 'Drink', 'Food', 'Dessert'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // Tambahkan StatefulBuilder agar dropdown bisa berubah
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text('Edit Menu', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Nama Menu',
                  labelStyle: TextStyle(color: Colors.grey),
                ),
              ),
              TextField(
                controller: priceController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  labelStyle: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              // GANTI TEXTFIELD KATEGORI DENGAN DROPDOWN
              DropdownButtonFormField<String>(
                value: categories.contains(selectedEditCategory)
                    ? selectedEditCategory
                    : categories.first,
                dropdownColor: const Color(0xFF1E1E1E),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  labelStyle: TextStyle(color: Colors.grey),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                ),
                items: categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setDialogState(() {
                    selectedEditCategory = newValue!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9A66B),
              ),
              onPressed: () {
                FirebaseFirestore.instance
                    .collection('products')
                    .doc(docId)
                    .update({
                      'name': nameController.text,
                      'price': double.parse(priceController.text),
                      'category':
                          selectedEditCategory, // Gunakan hasil pilihan dropdown
                    });
                Navigator.pop(context);
              },
              child: const Text(
                'Simpan',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String docId, String menuName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Hapus Menu?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Hapus "$menuName" secara permanen?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('products')
                  .doc(docId)
                  .delete();
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildQuantityControl(MenuItem menu, int currentQuantity) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, color: Colors.white, size: 16),
            onPressed: () => removeFromCart(menu),
          ),
          Text(
            '$currentQuantity',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 16),
            onPressed: () => addToCart(menu),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(MenuItem menu) {
    return ElevatedButton.icon(
      onPressed: () => addToCart(menu),
      icon: const Icon(Icons.add_shopping_cart, size: 16),
      label: const Text('Tambah'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 83, 175, 76),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Séraya',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GrafikMingguan()),
            ),
            icon: const Icon(Icons.bar_chart_rounded, color: Colors.white),
            tooltip: 'Laporan Penjualan',
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TransactionHistoryPage(),
              ),
            ),
            icon: const Icon(Icons.history, color: Colors.white),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddMenuPage()),
            ),
            icon: const Icon(Icons.add, color: Colors.white),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CartPage()),
            ).then((_) => setState(() {})),
            icon: const Icon(Icons.shopping_cart, color: Colors.black),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFC9A66B),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage(
              'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=1200&q=80',
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFC9A66B)),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            Set<String> catSet = {'All'};
            for (var d in docs) {
              catSet.add(d['category'] ?? 'Other');
            }
            List<String> dynamicCategories = catSet.toList();

            final filteredDocs = selectedCategory == 'All'
                ? docs
                : docs.where((d) => d['category'] == selectedCategory).toList();

            return Column(
              children: [
                // Filter Kategori
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    itemCount: dynamicCategories.length,
                    itemBuilder: (context, index) {
                      final cat = dynamicCategories[index];
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ElevatedButton(
                          onPressed: () =>
                              setState(() => selectedCategory = cat),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected
                                ? const Color(0xFFC9A66B)
                                : Colors.black45,
                            foregroundColor: isSelected
                                ? Colors.black
                                : Colors.white,
                          ),
                          child: Text(cat),
                        ),
                      );
                    },
                  ),
                ),

                // Grid Menu
                // Grid Menu
                Expanded(
                  child: filteredDocs.isEmpty
                      ? const Center(
                          child: Text(
                            "Belum ada menu",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                // DIUBAH: Nilai lebih besar (1.2 - 1.4) membuat kotak lebih pendek/kecil
                                childAspectRatio: 1.5,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            final doc = filteredDocs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            
                            // --- TAMBAHKAN LOGIKA DETEKSI OTOMATIS DISINI ---
                            String rawCategory = data['category'] ?? '';
                            String menuName = (data['name'] ?? '')
                                .toString()
                                .toLowerCase();

                            // Jika kategori di database kosong, coba tebak dari nama
                            if (rawCategory.isEmpty) {
                              if (menuName.contains('coffee') ||
                                  menuName.contains('latte') ||
                                  menuName.contains('cappuccino')) {
                                rawCategory = 'Coffee';
                              } else if (menuName.contains('gelato') ||
                                  menuName.contains('dessert')) {
                                rawCategory = 'Dessert';
                              } else {
                                rawCategory = 'Food'; // Default terakhir
                              }
                            }

                            final menu = MenuItem(
                              id: doc.id,
                              name: data['name'] ?? '',
                              category: rawCategory, // Gunakan kategori yang sudah diproses
                              price: (data['price'] as num?)?.toDouble() ?? 0.0,
                            );

                            int currentQuantity = 0;
                            for (var item in MenuData.cart) {
                              if (item.menu.id == menu.id) {
                                currentQuantity = item.quantity;
                                break;
                              }
                            }

                            return GestureDetector(
                              onLongPress: () => _showOptionSheet(doc.id, data),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white10),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    // DIUBAH: Menggunakan start agar konten merapat ke atas
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        menu.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        menu.category,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rp ${menu.price.toInt()}',
                                        style: const TextStyle(
                                          color: Color(0xFFC9A66B),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      // Memberi jarak fleksibel yang tidak terlalu jauh
                                      const SizedBox(height: 12),
                                      currentQuantity > 0
                                          ? _buildQuantityControl(
                                              menu,
                                              currentQuantity,
                                            )
                                          : SizedBox(
                                              width: double
                                                  .infinity, // Tombol melebar penuh agar rapi
                                              height:
                                                  35, // Memperkecil tinggi tombol sedikit
                                              child: _buildAddButton(menu),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
