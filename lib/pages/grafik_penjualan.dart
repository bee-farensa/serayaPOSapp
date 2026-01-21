import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GrafikMingguan extends StatefulWidget {
  const GrafikMingguan({super.key});

  @override
  State<GrafikMingguan> createState() => _GrafikMingguanState();
}

class _GrafikMingguanState extends State<GrafikMingguan> {
  DateTime fokusTanggal = DateTime.now();
  late Future<Map<String, Map<String, double>>> _weeklyDataFuture;

  @override
  void initState() {
    super.initState();
    _weeklyDataFuture = getWeeklyData(fokusTanggal);
  }

  void _refreshData() {
    setState(() {
      _weeklyDataFuture = getWeeklyData(fokusTanggal);
    });
  }

  // --- 1. FUNGSI GENERATE PDF BULANAN DENGAN TOP 3 MENU ---
  Future<void> generateMonthlyPdf(DateTime date) async {
    final pdf = pw.Document();
    DateTime awalBulan = DateTime(date.year, date.month, 1);
    DateTime akhirBulan = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    // Ambil data transaksi dari Firebase
    final snapshot = await FirebaseFirestore.instance
        .collection('transactions')
        .where('timestamp', isGreaterThanOrEqualTo: awalBulan)
        .where('timestamp', isLessThanOrEqualTo: akhirBulan)
        .get();

    double totalPendapatan = 0;
    Map<String, int> produkTerjual = {};
    List<List<String>> dataTabel = [
      ['No', 'Tanggal', 'Produk', 'Kategori', 'Total'],
    ];

    int nomor = 1;
    for (var doc in snapshot.docs) {
      DateTime tgl = (doc['timestamp'] as Timestamp).toDate();
      List<dynamic> items = doc['items'] ?? [];

      for (var item in items) {
        String nama = item['name'] ?? '-';
        int qty = (item['quantity'] as num?)?.toInt() ?? 0;
        double subtotal = (item['subtotal'] as num?)?.toDouble() ?? 0.0;
        
        // Hitung total dan tabel
        totalPendapatan += subtotal;
        produkTerjual[nama] = (produkTerjual[nama] ?? 0) + qty;

        dataTabel.add([
          nomor.toString(),
          DateFormat('dd/MM/yy').format(tgl),
          nama,
          item['category'] ?? '-',
          "Rp ${NumberFormat('#,###').format(subtotal)}",
        ]);
        nomor++;
      }
    }

    // Urutkan Top 3 Menu Terlaris
    var top3List = produkTerjual.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    String ringkasanTerlaris = top3List.isEmpty 
        ? "Belum ada data" 
        : top3List.take(3).map((e) => "${e.key} (${e.value} pcs)").join(", ");

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("LAPORAN PENJUALAN SÉRAYA",
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text("Periode: ${DateFormat('MMMM yyyy').format(date)}"),
              pw.SizedBox(height: 5),
              pw.Text("Top 3 Menu: $ringkasanTerlaris", 
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                data: dataTabel,
                cellAlignment: pw.Alignment.centerLeft,
              ),
              pw.SizedBox(height: 20),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  "TOTAL PENDAPATAN: Rp ${NumberFormat('#,###').format(totalPendapatan)}",
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Laporan_${DateFormat('MMM_yyyy').format(date)}.pdf',
    );
  }

  // --- 2. FUNGSI AMBIL DATA GRAFIK ---
  Future<Map<String, Map<String, double>>> getWeeklyData(DateTime date) async {
    Map<String, Map<String, double>> dataMingguan = {
      'Mon': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Tue': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Wed': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Thu': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Fri': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Sat': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
      'Sun': {'food': 0, 'coffee': 0, 'drink': 0, 'dessert': 0},
    };

    DateTime awalMinggu = date.subtract(Duration(days: date.weekday - 1));
    awalMinggu = DateTime(awalMinggu.year, awalMinggu.month, awalMinggu.day);
    DateTime akhirMinggu = awalMinggu.add(const Duration(days: 7));

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('transactions')
          .where('timestamp', isGreaterThanOrEqualTo: awalMinggu)
          .where('timestamp', isLessThan: akhirMinggu)
          .get();

      for (var doc in snapshot.docs) {
        var rawData = doc.data() as Map<String, dynamic>;
        List<dynamic> items = rawData['items'] ?? [];
        String hari = DateFormat('E').format((rawData['timestamp'] as Timestamp).toDate());

        for (var item in items) {
          double subtotal = (item['subtotal'] as num?)?.toDouble() ?? 0.0;
          String katAsli = (item['category'] ?? 'food').toString().toLowerCase();
          
          String kategoriTujuan = 'food';
          if (katAsli.contains('coffee')) {
            kategoriTujuan = 'coffee';
          } else if (katAsli.contains('drink')) {
            kategoriTujuan = 'drink';
          } else if (katAsli.contains('dessert') || katAsli.contains('snack')) {
            kategoriTujuan = 'dessert';
          }

          if (dataMingguan.containsKey(hari)) {
            dataMingguan[hari]![kategoriTujuan] = (dataMingguan[hari]![kategoriTujuan] ?? 0) + subtotal;
          }
        }
      }
    } catch (e) {
      debugPrint("Firestore Error: $e");
    }
    return dataMingguan;
  }

  @override
  Widget build(BuildContext context) {
    DateTime awal = fokusTanggal.subtract(Duration(days: fokusTanggal.weekday - 1));
    DateTime akhir = awal.add(const Duration(days: 6));
    String rangeTanggal = "${DateFormat('d MMM').format(awal)} - ${DateFormat('d MMM').format(akhir)}";

    return Scaffold(
      backgroundColor: const Color(0xFF1B1E23),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(rangeTanggal, style: const TextStyle(color: Colors.white, fontSize: 14)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: () => generateMonthlyPdf(fokusTanggal),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () {
              fokusTanggal = fokusTanggal.subtract(const Duration(days: 7));
              _refreshData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: () {
              fokusTanggal = fokusTanggal.add(const Duration(days: 7));
              _refreshData();
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, Map<String, double>>>(
        future: _weeklyDataFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          var data = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
                  child: BarChart(
                    BarChartData(
                      maxY: 1000000, // Kamu bisa sesuaikan limit max pendapatan di sini
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, m) {
                              const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                              return v >= 0 && v < 7 
                                ? Text(days[v.toInt()], style: const TextStyle(color: Colors.white70, fontSize: 10))
                                : const Text("");
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (v, m) => Text("${(v / 1000).toInt()}k", 
                                style: const TextStyle(color: Colors.white70, fontSize: 10)),
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(show: true, drawVerticalLine: false, 
                          getDrawingHorizontalLine: (v) => FlLine(color: Colors.white10)),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(7, (i) {
                        String h = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i];
                        return makeStackedGroup(
                          i,
                          data[h]!['food']!,
                          data[h]!['coffee']!,
                          data[h]!['drink']!,
                          data[h]!['dessert']!,
                        );
                      }),
                    ),
                  ),
                ),
              ),
              _buildLegend(),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 15,
      children: [
        _indicator(const Color(0xFF7ED957), "Food"),
        _indicator(const Color(0xFF6F4E37), "Coffee"),
        _indicator(const Color(0xFF48CAE4), "Drink"),
        _indicator(const Color(0xFFF8A448), "Dessert"),
      ],
    );
  }

  Widget _indicator(Color c, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10, color: c),
      const SizedBox(width: 4),
      Text(t, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );

  BarChartGroupData makeStackedGroup(int x, double f, double c, double dr, double ds) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: f + c + dr + ds,
          width: 18,
          borderRadius: BorderRadius.circular(2),
          rodStackItems: [
            BarChartRodStackItem(0, f, const Color(0xFF7ED957)),
            BarChartRodStackItem(f, f + c, const Color(0xFF6F4E37)),
            BarChartRodStackItem(f + c, f + c + dr, const Color(0xFF48CAE4)),
            BarChartRodStackItem(f + c + dr, f + c + dr + ds, const Color(0xFFF8A448)),
          ],
        ),
      ],
    );
  }
}