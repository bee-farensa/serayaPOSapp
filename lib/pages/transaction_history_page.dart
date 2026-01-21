import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  // Secara default, tanggal yang dipilih adalah hari ini
  DateTime selectedDate = DateTime.now();

  // Fungsi untuk memunculkan kalender
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020), // Batas tahun paling lama
      lastDate: DateTime.now(), // Tidak bisa pilih tanggal masa depan
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFC9A66B), // Warna emas
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _showReceiptDialog(BuildContext context, Map<String, dynamic> data) {
    final List items = data['items'] ?? [];
    final timestamp = data['timestamp'] as Timestamp;
    final formattedDate = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(timestamp.toDate());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white, // Warna putih seperti kertas
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Séraya Cafe",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black,
              ),
            ),
            Text(
              "Jl. Soekarno Hatta No. 15, Malang",
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            Divider(color: Colors.black26),
            Text(
              formattedDate,
              style: TextStyle(fontSize: 12, color: Colors.black),
            ),
            Text(
              "Pelanggan: ${data['customerName']}",
              style: TextStyle(fontSize: 12, color: Colors.black),
            ),
            Divider(color: Colors.black26),

            // List Item di dalam struk
            ...items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${item['name']} x${item['quantity']}",
                          style: TextStyle(color: Colors.black),
                        ),
                        Text(
                          "Rp ${item['subtotal']}",
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),

            Divider(color: Colors.black26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TOTAL",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "Rp ${data['totalPrice']}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text(
              "Terima Kasih Atas Kunjungannya!",
              style: TextStyle(
                fontSize: 10,
                fontStyle: FontStyle.italic,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Tutup"),
          ),
          
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Laporan Penjualan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          // TOMBOL KALENDER
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Color(0xFFC9A66B)),
            onPressed: () => _selectDate(context),
          ),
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
              Colors.black.withOpacity(0.9),
              BlendMode.darken,
            ),
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('transactions')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFC9A66B)),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "Belum ada data transaksi",
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            // FILTER: Sekarang menggunakan 'selectedDate' (bukan 'now' lagi)
            final filteredDocs = snapshot.data!.docs.where((doc) {
              var data = doc.data() as Map<String, dynamic>;
              if (data['timestamp'] == null) return false;

              DateTime transactionDate = (data['timestamp'] as Timestamp)
                  .toDate();

              // Cek apakah tanggal sama dengan tanggal yang dipilih user di kalender
              return transactionDate.day == selectedDate.day &&
                  transactionDate.month == selectedDate.month &&
                  transactionDate.year == selectedDate.year;
            }).toList();

            double totalPendapatan = 0;
            for (var doc in filteredDocs) {
              var data = doc.data() as Map<String, dynamic>;
              totalPendapatan += (data['totalPrice'] as num).toDouble();
            }

            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9A66B),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pendapatan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Menampilkan tanggal yang sedang dilihat
                          Text(
                            DateFormat('dd MMMM yyyy').format(selectedDate),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Rp ${totalPendapatan.toInt()}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filteredDocs.isEmpty
                      ? const Center(
                          child: Text(
                            "Tidak ada transaksi pada tanggal ini",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            // ... (Isi ListView sama dengan kode sebelumnya)
                            final data =
                                filteredDocs[index].data()
                                    as Map<String, dynamic>;
                            final List items = data['items'] ?? [];
                            final ts = data['timestamp'] as Timestamp;
                            String formattedTime = DateFormat(
                              'HH:mm',
                            ).format(ts.toDate());

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              color: Colors.white.withOpacity(0.08),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: Colors.white10),
                              ),
                              child: ExpansionTile(
                                onExpansionChanged: (bool expanded) {
                                  if (expanded) {
                                    _showReceiptDialog(context, data);
                                  }
                                },
                                title: Text(
                                  data['customerName']?.toUpperCase() ??
                                      'TANPA NAMA',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Jam $formattedTime - Rp ${data['totalPrice'].toInt()}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                children: items
                                    .map(
                                      (item) => ListTile(
                                        title: Text(
                                          '${item['name']} x${item['quantity']}',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        trailing: Text(
                                          'Rp ${item['subtotal']}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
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
