import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sistem_kasir_uts/pages/home_page.dart';

class PemilikPage extends StatefulWidget {
  const PemilikPage({super.key});

  @override
  State<PemilikPage> createState() => _PemilikPageState();
}

class _PemilikPageState extends State<PemilikPage> {
  double weeklyProfit = 0;
  double monthlyProfit = 0;
  double yearlyProfit = 0;
  double dailyProfit = 0;

  Map<String, int> itemFrequency = {};
  Map<String, int> suplierFrequency = {};
  Map<String, int> kategoriFrequency = {};

  List<double> last7DaysProfit = List.filled(7, 0);
  List<String> last7DaysLabels = [];

  final List<String> profitLabels = [
    'Hari Ini',
    'Minggu Ini',
    'Bulan Ini',
    'Tahun Ini',
  ];

  final List<IconData> profitIcons = [
    Icons.today,
    Icons.calendar_view_week,
    Icons.calendar_today,
    Icons.calendar_month,
  ];

  final List<Color> profitColors = [
    Colors.teal,
    Colors.blue,
    Colors.orange,
    Colors.green,
  ];

  List<double> get profitValues => [
    dailyProfit,
    weeklyProfit,
    monthlyProfit,
    yearlyProfit,
  ];

  Map<String, double> itemTotalKeuntungan = {};

  // 1. Tambahkan variabel untuk chart suplier
  Map<String, int> suplierBarangCount = {};

  @override
  void initState() {
    super.initState();
    fetchProfitStats();
    fetchTopSuplierStats();
    fetchKategoriFromBarang();
    fetchTopBarangByKeuntungan(); // panggil di sini
    fetchTopSuplierByBarang(); // tambahkan ini
  }

  Future<void> fetchProfitStats() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfYear = DateTime(now.year, 1, 1);
    final startOfDay = DateTime(now.year, now.month, now.day);

    final allTransactions =
        await FirebaseFirestore.instance.collection('LaporanPenjualan').get();

    double weekProfit = 0;
    double monthProfit = 0;
    double yearProfit = 0;
    double dayProfit = 0;

    Map<String, int> itemCount = {};

    for (var doc in allTransactions.docs) {
      DateTime date;
      final tanggalField = doc['tanggal'];

      if (tanggalField is Timestamp) {
        date = tanggalField.toDate();
      } else if (tanggalField is String) {
        date = DateTime.tryParse(tanggalField) ?? DateTime(2000);
      } else {
        continue;
      }

      final items = doc['items'] as List<dynamic>? ?? [];
      double transactionProfit = 0;

      for (var item in items) {
        final hargaModal = (item['hargaModal'] ?? 0).toDouble();
        final hargaSetelahDiskon = (item['hargaSetelahDiskon'] ?? 0).toDouble();
        final jumlah = (item['jumlah'] ?? 0) as int;

        final profitItem = (hargaSetelahDiskon - hargaModal) * jumlah;
        transactionProfit += profitItem;

        final nama = item['nama'] ?? 'Unknown';
        itemCount[nama] = (itemCount[nama] ?? 0) + jumlah;
      }

      if (date.isAfter(startOfWeek.subtract(const Duration(days: 1)))) {
        weekProfit += transactionProfit;
      }
      if (date.isAfter(startOfMonth.subtract(const Duration(days: 1)))) {
        monthProfit += transactionProfit;
      }
      if (date.isAfter(startOfYear.subtract(const Duration(days: 1)))) {
        yearProfit += transactionProfit;
      }
      if (date.isAfter(startOfDay.subtract(const Duration(days: 1)))) {
        dayProfit += transactionProfit;
      }

      if (now.difference(date).inDays < 7) {
        final index = now.difference(date).inDays;
        last7DaysProfit[index] += transactionProfit;
      }
    }

    last7DaysLabels = [];
    last7DaysProfit = List.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: 6 - i));
      final label = "${date.day}/${date.month}";
      last7DaysLabels.add(label);
      double profit = 0;
      for (var doc in allTransactions.docs) {
        DateTime tgl;
        final tanggalField = doc['tanggal'];
        if (tanggalField is Timestamp) {
          tgl = tanggalField.toDate();
        } else if (tanggalField is String) {
          tgl = DateTime.tryParse(tanggalField) ?? DateTime(2000);
        } else {
          continue;
        }
        if (tgl.year == date.year &&
            tgl.month == date.month &&
            tgl.day == date.day) {
          final items = doc['items'] as List<dynamic>? ?? [];
          for (var item in items) {
            final hargaModal = (item['hargaModal'] ?? 0).toDouble();
            final hargaSetelahDiskon =
                (item['hargaSetelahDiskon'] ?? 0).toDouble();
            final jumlah = (item['jumlah'] ?? 0) as int;
            profit += (hargaSetelahDiskon - hargaModal) * jumlah;
          }
        }
      }
      last7DaysProfit[i] = profit;
    }

    setState(() {
      weeklyProfit = weekProfit;
      monthlyProfit = monthProfit;
      yearlyProfit = yearProfit;
      dailyProfit = dayProfit;
      itemFrequency = itemCount;
    });
  }

  Future<void> fetchTopSuplierStats() async {
    final allTransactions =
        await FirebaseFirestore.instance.collection('LaporanPenjualan').get();

    Map<String, int> suplierCount = {};

    for (var doc in allTransactions.docs) {
      final items = doc['items'] as List<dynamic>? ?? [];
      for (var item in items) {
        final suplier = item['suplier'] ?? 'Unknown';
        final jumlah = (item['jumlah'] ?? 0) as int;
        suplierCount[suplier] = (suplierCount[suplier] ?? 0) + jumlah;
      }
    }

    setState(() {
      suplierFrequency = suplierCount;
    });
  }

  Future<void> fetchTopKategoriStats() async {
    final allTransactions =
        await FirebaseFirestore.instance.collection('LaporanPenjualan').get();

    Map<String, int> kategoriCount = {};

    for (var doc in allTransactions.docs) {
      final items = doc['items'] as List<dynamic>? ?? [];
      for (var item in items) {
        final kategori = item['kategori'] ?? 'Unknown';
        final jumlah = (item['jumlah'] ?? 0) as int;
        kategoriCount[kategori] = (kategoriCount[kategori] ?? 0) + jumlah;
      }
    }

    setState(() {
      kategoriFrequency = kategoriCount;
    });
  }

  Future<void> fetchKategoriFromBarang() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('Barang').get();

    Map<String, int> kategoriCount = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final kategori = data['kategori'] ?? 'Unknown';
      kategoriCount[kategori] = (kategoriCount[kategori] ?? 0) + 1;
    }

    setState(() {
      kategoriFrequency = kategoriCount;
    });
  }

  Future<void> fetchTopBarangByKeuntungan() async {
    final allTransactions =
        await FirebaseFirestore.instance.collection('LaporanPenjualan').get();

    Map<String, double> totalKeuntunganMap = {};
    Map<String, int> jumlahTerjualMap = {};

    for (var doc in allTransactions.docs) {
      final items = doc['items'] as List<dynamic>? ?? [];
      for (var item in items) {
        final nama = item['nama'] ?? 'Unknown';
        final hargaJual = (item['hargaSetelahDiskon'] ?? 0).toDouble();
        final hargaBeli = (item['hargaModal'] ?? 0).toDouble();
        final jumlah = (item['jumlah'] ?? 0) as int;
        final keuntungan = (hargaJual - hargaBeli) * jumlah;
        totalKeuntunganMap[nama] = (totalKeuntunganMap[nama] ?? 0) + keuntungan;
        jumlahTerjualMap[nama] = (jumlahTerjualMap[nama] ?? 0) + jumlah;
      }
    }

    setState(() {
      itemTotalKeuntungan = totalKeuntunganMap;
      _jumlahTerjualKeuntunganMap = jumlahTerjualMap;
    });
  }

  // 3. Tambahkan fungsi untuk mengambil data top 5 suplier dari koleksi Barang
  Future<void> fetchTopSuplierByBarang() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('Barang').get();

    Map<String, int> suplierCount = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final suplier = data['suplier'] ?? 'Unknown';
      suplierCount[suplier] = (suplierCount[suplier] ?? 0) + 1;
    }

    setState(() {
      suplierBarangCount = suplierCount;
    });
  }

  late Map<String, int> _jumlahTerjualKeuntunganMap;

  Future<Map<String, dynamic>> getItemsAndTotalForPeriod(int index) async {
    final now = DateTime.now();
    DateTime start, end;
    if (index == 0) {
      // Hari ini
      start = DateTime(now.year, now.month, now.day);
      end = start.add(const Duration(days: 1));
    } else if (index == 1) {
      // Minggu ini
      start = now.subtract(Duration(days: now.weekday - 1));
      end = start.add(const Duration(days: 7));
    } else if (index == 2) {
      // Bulan ini
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 1);
    } else {
      // Tahun ini
      start = DateTime(now.year, 1, 1);
      end = DateTime(now.year + 1, 1, 1);
    }

    final snapshot =
        await FirebaseFirestore.instance.collection('LaporanPenjualan').get();
    Map<String, int> itemMap = {};
    double total = 0;

    for (var doc in snapshot.docs) {
      DateTime date;
      final tanggalField = doc['tanggal'];
      if (tanggalField is Timestamp) {
        date = tanggalField.toDate();
      } else if (tanggalField is String) {
        date = DateTime.tryParse(tanggalField) ?? DateTime(2000);
      } else {
        continue;
      }
      if (date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          date.isBefore(end)) {
        final items = doc['items'] as List<dynamic>? ?? [];
        for (var item in items) {
          final nama = item['nama'] ?? 'Unknown';
          final jumlah = (item['jumlah'] ?? 0) as int;
          final harga = (item['hargaSetelahDiskon'] ?? 0).toDouble();
          itemMap[nama] = (itemMap[nama] ?? 0) + jumlah;
          total += harga * jumlah;
        }
      }
    }
    return {'items': itemMap, 'total': total};
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(icon, size: 30, color: color),
              radius: 28,
            ),
            const SizedBox(width: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPieChartBarangTerlaris() {
    final sortedItems =
        itemFrequency.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final topItems = sortedItems.take(5).toList();

    if (topItems.isEmpty) {
      return const Text('Belum ada data barang paling laku');
    }

    int? touchedIndex;

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            SizedBox(
              height: 220,
              child: GestureDetector(
                onScaleUpdate: (details) {
                  // Anda bisa mengatur variabel scale dan rebuild chart dengan ukuran berbeda
                },
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 1,
                  maxScale: 2.5,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        for (int i = 0; i < topItems.length; i++)
                          PieChartSectionData(
                            value: topItems[i].value.toDouble(),
                            title: topItems[i].key,
                            color:
                                touchedIndex == i
                                    ? Colors.teal
                                    : Colors.primaries[i % Colors.primaries.length]
                                        .withOpacity(0.8),
                            radius: touchedIndex == i ? 80 : 60,
                            titleStyle: TextStyle(
                              fontSize: touchedIndex == i ? 14 : 10,
                              color: Colors.white,
                              fontWeight:
                                  touchedIndex == i
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                              shadows:
                                  touchedIndex == i
                                      ? [
                                        const Shadow(
                                          color: Colors.black26,
                                          blurRadius: 8,
                                        ),
                                      ]
                                      : [],
                            ),
                            badgeWidget:
                                touchedIndex == i
                                    ? Icon(
                                      Icons.star,
                                      color: Colors.amber.shade700,
                                      size: 24,
                                    )
                                    : null,
                            badgePositionPercentageOffset: .98,
                          ),
                      ],
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      pieTouchData: PieTouchData
                      (
                        touchCallback: (event, response) 
                        {
                          if (response != null &&
                              response.touchedSection != null &&
                              event is FlTapUpEvent) {
                            final idx =
                                response.touchedSection!.touchedSectionIndex;
                            if (idx >= 0 && idx < topItems.length) {
                              setState(() {
                                touchedIndex = idx;
                              });
                              showGeneralDialog(
                                context: context,
                                barrierDismissible: true,
                                barrierLabel: 'Info',
                                transitionDuration: const Duration(
                                  milliseconds: 300,
                                ),
                                pageBuilder: (context, anim1, anim2) {
                                  return const SizedBox.shrink();
                                },
                                transitionBuilder: (context, anim1, anim2, child) {
                                  // Hitung total harga penjualan dan keuntungan bersih barang ini dari seluruh transaksi
                                  Future<Map<String, double>>
                                  getTotalPenjualanDanKeuntunganBarang(
                                    String namaBarang,
                                  ) async {
                                    double totalPenjualan = 0;
                                    double totalKeuntungan = 0;
                                    final allTransactions =
                                        await FirebaseFirestore.instance
                                            .collection('LaporanPenjualan')
                                            .get();
                                    for (var doc in allTransactions.docs) {
                                      final items =
                                          doc['items'] as List<dynamic>? ?? [];
                                      for (var item in items) {
                                        if (item['nama'] == namaBarang) {
                                          final harga =
                                              (item['hargaSetelahDiskon'] ?? 0)
                                                  .toDouble();
                                          final hargaModal =
                                              (item['hargaModal'] ?? 0).toDouble();
                                          final jumlah =
                                              (item['jumlah'] ?? 0) as int;
                                          totalPenjualan += harga * jumlah;
                                          totalKeuntungan +=
                                              (harga - hargaModal) * jumlah;
                                        }
                                      }
                                    }
                                    return {
                                      'penjualan': totalPenjualan,
                                      'keuntungan': totalKeuntungan,
                                    };
                                  }

                                  return FutureBuilder<Map<String, double>>(
                                    future: getTotalPenjualanDanKeuntunganBarang(
                                      topItems[idx].key,
                                    ),
                                    builder: (context, snapshot) {
                                      final totalHarga =
                                          snapshot.data?['penjualan'] ?? 0;
                                      final totalKeuntungan =
                                          snapshot.data?['keuntungan'] ?? 0;
                                      return Transform.scale(
                                        scale: anim1.value,
                                        child: Opacity(
                                          opacity: anim1.value,
                                          child: AlertDialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                16,
                                              ),
                                            ),
                                            title: Text(
                                              topItems[idx].key,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.shopping_cart,
                                                  size: 48,
                                                  color: Colors.teal,
                                                ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  'Barang ini sudah dibeli sebanyak:',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  '${topItems[idx].value} kali',
                                                  style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.teal,
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                const Divider(),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Total Penjualan:',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Rp ${totalHarga.toStringAsFixed(0)}',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.teal,
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                Text(
                                                  'Keuntungan Bersih:',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Rp ${totalKeuntungan.toStringAsFixed(0)}',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.green,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        );
                                    },
                                  );
                                      
                                    
                                },
                              );
                            };
                          } else if (event is FlTapUpEvent) {
                            setState(() {
                              touchedIndex = null;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (touchedIndex != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        topItems[touchedIndex!].key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.teal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${topItems[touchedIndex!].value} kali dibeli',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget buildPieChartTopKategori() {
    final sortedKategori =
        kategoriFrequency.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final topKategori = sortedKategori.take(5).toList();

    if (topKategori.isEmpty) {
      return const Text('Belum ada data kategori.');
    }

    int? touchedIndex;

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: [
                    for (int i = 0; i < topKategori.length; i++)
                      PieChartSectionData(
                        value: topKategori[i].value.toDouble(),
                        title: topKategori[i].key,
                        color:
                            touchedIndex == i
                                ? Colors.deepOrange
                                : Colors
                                    .primaries[(i + 5) %
                                        Colors.primaries.length]
                                    .withOpacity(0.8),
                        radius: touchedIndex == i ? 80 : 60,
                        titleStyle: TextStyle(
                          fontSize: touchedIndex == i ? 14 : 10,
                          color: Colors.white,
                          fontWeight:
                              touchedIndex == i
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                          shadows:
                              touchedIndex == i
                                  ? [
                                    const Shadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                    ),
                                  ]
                                  : [],
                        ),
                        badgeWidget:
                            touchedIndex == i
                                ? const Icon(
                                  Icons.category,
                                  color: Colors.deepOrange,
                                  size: 24,
                                )
                                : null,
                        badgePositionPercentageOffset: .98,
                      ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      if (response != null &&
                          response.touchedSection != null &&
                          event is FlTapUpEvent) {
                        final idx =
                            response.touchedSection!.touchedSectionIndex;
                        if (idx >= 0 && idx < topKategori.length) {
                          setState(() {
                            touchedIndex = idx;
                          });
                          showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: Text(topKategori[idx].key),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.category,
                                        size: 48,
                                        color: Colors.deepOrange,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Jumlah barang dalam kategori:',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${topKategori[idx].value} barang',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.deepOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          );
                        }
                      } else if (event is FlTapUpEvent) {
                        setState(() {
                          touchedIndex = null;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
            if (touchedIndex != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.shade50,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepOrange.withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        topKategori[touchedIndex!].key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.deepOrange,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${topKategori[touchedIndex!].value} barang',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget buildBarChart(
    String title,
    List<double> data,
    List<String> labels, [
    List<Color>? colors,
  ]) {
    int? touchedIndex;
    return StatefulBuilder(
      builder: (context, setState) {
        return Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          margin: const EdgeInsets.symmetric(vertical: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      colors: [
                        Colors.teal,
                        Colors.blue,
                        Colors.orange,
                        Colors.green,
                      ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      barGroups: [
                        for (int i = 0; i < data.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: data[i],
                                color:
                                    touchedIndex == i
                                        ? Colors.amber
                                        : (colors != null && i < colors.length
                                            ? colors[i]
                                            : Colors.teal),
                                width: touchedIndex == i ? 26 : 18,
                                borderRadius: BorderRadius.circular(8),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY:
                                      data.reduce((a, b) => a > b ? a : b) *
                                      1.1,
                                  color: Colors.grey.shade200,
                                ),
                              ),
                            ],
                          ),
                      ],
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: true),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              return idx >= 0 && idx < labels.length
                                  ? Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      labels[idx],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight:
                                            touchedIndex == idx
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                        color:
                                            touchedIndex == idx
                                                ? Colors.teal
                                                : Colors.black87,
                                      ),
                                    ),
                                  )
                                  : const SizedBox();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                      barTouchData: BarTouchData(
                        enabled: true,
                        handleBuiltInTouches: true, // Aktifkan gesture bawaan
                        touchTooltipData: BarTouchTooltipData(
                          tooltipBgColor: Colors.teal.shade100,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${labels[group.x]}: ',
                              const TextStyle(
                                color: Colors.teal,
                                fontWeight: FontWeight.bold,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Rp ${rod.toY.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        touchCallback: (event, response) {
                          if (response != null &&
                              response.spot != null &&
                              event is FlTapUpEvent) {
                            setState(() {
                              touchedIndex =
                                  response.spot!.touchedBarGroupIndex;
                            });
                          } else if (event is FlTapUpEvent) {
                            setState(() {
                              touchedIndex = null;
                            });
                          }
                        },
                      ),
                      // Aktifkan zoom dan pan
                      minY: 0,
                      maxY:data.isNotEmpty? data.reduce((a, b) => a > b ? a : b) * 1.2:1,
                      // Tambahkan ini:
                      extraLinesData: const ExtraLinesData(), // agar bisa pan/zoom
                      // Untuk zoom dan pan:
                      // fl_chart v0.60+ mendukung pan/zoom dengan gesture jika handleBuiltInTouches: true
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _weekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - 1;
    final firstMonday = firstDayOfYear.subtract(Duration(days: daysOffset));
    return ((date.difference(firstMonday).inDays) / 7).ceil();
  }

  int? pressedIndex; // tambahkan di atas build() untuk state pressed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pemilik'),
        // backgroundColor dan foregroundColor otomatis dari theme
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.home, color: Colors.teal),
                      label: const Text(
                        'Kembali ke Menu',
                        style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => const HomePage(),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 500),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.local_shipping),
                      label: const Text('Lihat Data Suplier'),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const _DialogDataSuplier(),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.inventory_2, color: Colors.white),
                      label: const Text('Lihat Data Barang'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const _DialogDataBarang(),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.receipt_long, color: Colors.white),
                      label: const Text('Lihat Laporan Penjualan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const _DialogLaporanPenjualan(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: PageView.builder(
                  itemCount: profitLabels.length,
                  controller: PageController(viewportFraction: 0.85),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTapDown: (_) {
                        setState(() {
                          pressedIndex = index;
                        });
                      },
                      onTapUp: (_) async {
                        setState(() {
                          pressedIndex = null;
                        });

                        final result = await getItemsAndTotalForPeriod(index);
                        final items = result['items'] as Map<String, int>;
                        final total = result['total'] as double;

                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text(
                                'Detail Penjualan ${profitLabels[index]}',
                              ),
                              content: SizedBox(
                                width: 300,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (items.isEmpty)
                                      const Text('Tidak ada transaksi.'),
                                    if (items.isNotEmpty)
                                      ...items.entries.map(
                                        (e) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                          child: Text('${e.key} : ${e.value}x'),
                                        ),
                                      ),
                                    const Divider(),
                                    Text(
                                      'Total: Rp ${total.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Tutup'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      onTapCancel: () {
                        setState(() {
                          pressedIndex = null;
                        });
                      },
                      child: AnimatedScale(
                        scale: pressedIndex == index ? 0.95 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              colors: [
                                profitColors[index].withOpacity(0.9),
                                profitColors[index].withOpacity(0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: profitColors[index].withOpacity(0.18),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: 18,
                                top: 18,
                                child: Icon(
                                  profitIcons[index],
                                  color: Colors.white.withOpacity(0.25),
                                  size: 60,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      profitLabels[index],
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Rp ${profitValues[index].toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Tampilkan tanggal/keterangan kalender
                                    if (index == 0)
                                      Text(
                                        'Tanggal: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      )
                                    else if (index == 1)
                                      Text(
                                        'Minggu ke-${_weekOfYear(DateTime.now())}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      )
                                    else if (index == 2)
                                      Text(
                                        'Bulan: ${DateTime.now().month}/${DateTime.now().year}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      )
                                    else if (index == 3)
                                      Text(
                                        'Tahun: ${DateTime.now().year}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      margin: const EdgeInsets.only(right: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Barang Paling Laku (Top 5)',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 600),
                              child: buildPieChartBarangTerlaris(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      margin: const EdgeInsets.only(left: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Barang dengan Keuntungan Terbesar (Top 5)',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.left,
                            ),
                            buildPieChartBarangKeuntunganTertinggi(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Statistik Keuntungan',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              buildBarChart(
                'Statistik Keuntungan',
                [dailyProfit, weeklyProfit, monthlyProfit, yearlyProfit],
                ['Hari Ini', 'Minggu Ini', 'Bulan Ini', 'Tahun Ini'],
                [Colors.teal, Colors.blue, Colors.orange, Colors.green],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: const Text(
                  'Statistik Keuntungan 7 Hari Terakhir',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),
              ),
              buildBarChart(
                'Pendapatan 7 Hari Terakhir',
                last7DaysProfit,
                last7DaysLabels,
                [for (int i = 0; i < 7; i++) Colors.teal],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: const Text(
                  'Top 5 Suplier Paling Banyak Menyediakan Barang',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),
              ),
              buildPieChartTopSuplierBarang(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildPieChartBarangKeuntunganTertinggi() {
    final sortedItems =
        itemTotalKeuntungan.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final topItems = sortedItems.take(5).toList();

    if (topItems.isEmpty) {
      return const Text('Belum ada data barang keuntungan terbesar');
    }

    int? touchedIndex;

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            SizedBox(
              height: 220,
              width: 320,
              child: PieChart(
                PieChartData(
                  sections: [
                    for (int i = 0; i < topItems.length; i++)
                      PieChartSectionData(
                        value: topItems[i].value,
                        title: topItems[i].key,
                        color:
                            touchedIndex == i
                                ? Colors.green
                                : Colors
                                    .primaries[(i + 3) %
                                        Colors.primaries.length]
                                    .withOpacity(0.8),
                        radius: touchedIndex == i ? 80 : 60,
                        titleStyle: TextStyle(
                          fontSize: touchedIndex == i ? 14 : 10,
                          color: Colors.white,
                          fontWeight:
                              touchedIndex == i
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                          shadows:
                              touchedIndex == i
                                  ? [
                                    const Shadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                    ),
                                  ]
                                  : [],
                        ),
                        badgeWidget:
                            touchedIndex == i
                                ? const Icon(
                                  Icons.trending_up,
                                  color: Colors.green,
                                  size: 24,
                                )
                                : null,
                        badgePositionPercentageOffset: .98,
                      ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      if (response != null &&
                          response.touchedSection != null &&
                          event is FlTapUpEvent) {
                        final idx =
                            response.touchedSection!.touchedSectionIndex;
                        if (idx >= 0 && idx < topItems.length) {
                          setState(() {
                            touchedIndex = idx;
                          });
                          showDialog(
                            context: context,
                            builder: (context) {
                              final namaBarang = topItems[idx].key;
                              final totalKeuntungan = topItems[idx].value;
                              final jumlahTerjual =
                                  _jumlahTerjualKeuntunganMap[namaBarang] ?? 0;
                              return AlertDialog(
                                title: Text(namaBarang),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.trending_up,
                                      size: 48,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Total Keuntungan:',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Rp ${totalKeuntungan.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Jumlah Terjual:',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '$jumlahTerjual kali',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                      } else if (event is FlTapUpEvent) {
                        setState(() {
                          touchedIndex = null;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildPieChartTopSuplierBarang() {
    final sortedSuplier =
        suplierBarangCount.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final topSuplier = sortedSuplier.take(5).toList();

    if (topSuplier.isEmpty) {
      return const Text('Belum ada data suplier.');
    }

    int? touchedIndex;

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: [
                    for (int i = 0; i < topSuplier.length; i++)
                      PieChartSectionData(
                        value: topSuplier[i].value.toDouble(),
                        title: topSuplier[i].key,
                        color:
                            touchedIndex == i
                                ? Colors.blue
                                : Colors
                                    .primaries[(i + 7) %
                                        Colors.primaries.length]
                                    .withOpacity(0.8),
                        radius: touchedIndex == i ? 80 : 60,
                        titleStyle: TextStyle(
                          fontSize: touchedIndex == i ? 14 : 10,
                          color: Colors.white,
                          fontWeight:
                              touchedIndex == i
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                          shadows:
                              touchedIndex == i
                                  ? [
                                    const Shadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                    ),
                                  ]
                                  : [],
                        ),
                        badgeWidget:
                            touchedIndex == i
                                ? const Icon(
                                  Icons.local_shipping,
                                  color: Colors.blue,
                                  size: 24,
                                )
                                : null,
                        badgePositionPercentageOffset: .98,
                      ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) async {
                      if (response != null &&
                          response.touchedSection != null &&
                          event is FlTapUpEvent) {
                        final idx =
                            response.touchedSection!.touchedSectionIndex;
                        if (idx >= 0 && idx < topSuplier.length) {
                          setState(() {
                            touchedIndex = idx;
                          });

                          // Ambil daftar barang dan keuntungan per barang dari suplier ini
                          final suplierNama = topSuplier[idx].key;
                          final barangSnapshot =
                              await FirebaseFirestore.instance
                                  .collection('Barang')
                                  .where('suplier', isEqualTo: suplierNama)
                                  .get();

                          List<Map<String, dynamic>> barangList = [];
                          for (var doc in barangSnapshot.docs) {
                            final data = doc.data();
                            final namaBarang = data['nama'] ?? '-';

                            // Hitung total keuntungan barang ini dari seluruh transaksi penjualan
                            double totalKeuntungan = 0;
                            final penjualanSnapshot =
                                await FirebaseFirestore.instance
                                    .collection('LaporanPenjualan')
                                    .get();
                            for (var penjualan in penjualanSnapshot.docs) {
                              final items =
                                  penjualan['items'] as List<dynamic>? ?? [];
                              for (var item in items) {
                                if (item['nama'] == namaBarang) {
                                  final hargaJual =
                                      (item['hargaSetelahDiskon'] ?? 0)
                                          .toDouble();
                                  final hargaBeli =
                                      (item['hargaModal'] ?? 0).toDouble();
                                  final jumlah = (item['jumlah'] ?? 0) as int;
                                  totalKeuntungan +=
                                      (hargaJual - hargaBeli) * jumlah;
                                }
                              }
                            }

                            barangList.add({
                              'nama': namaBarang,
                              'keuntungan': totalKeuntungan,
                            });
                          }

                          // Urutkan barang berdasarkan keuntungan terbesar
                          barangList.sort(
                            (a, b) => (b['keuntungan'] as double).compareTo(
                              a['keuntungan'] as double,
                            ),
                          );

                          showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: Text(
                                    'Barang oleh ${topSuplier[idx].key}',
                                  ),
                                  content: SizedBox(
                                    width: 400,
                                    child:
                                        barangList.isEmpty
                                            ? const Text(
                                              'Tidak ada barang dari suplier ini.',
                                            )
                                            : ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: barangList.length,
                                              itemBuilder: (context, i) {
                                                final barang = barangList[i];
                                                return ListTile(
                                                  title: Text(barang['nama']),
                                                  trailing: Text(
                                                    'Keuntungan: Rp ${barang['keuntungan'].toStringAsFixed(0)}',
                                                    style: const TextStyle(
                                                      color: Colors.green,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Tutup'),
                                    ),
                                  ],
                                ),
                          );
                        }
                      } else if (event is FlTapUpEvent) {
                        setState(() {
                          touchedIndex = null;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
            if (touchedIndex != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        topSuplier[touchedIndex!].key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${topSuplier[touchedIndex!].value} barang disuplai',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DialogDataSuplier extends StatelessWidget {
  const _DialogDataSuplier();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Data Suplier'),
      content: SizedBox(
        width: 400,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('suplier').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('Tidak ada data suplier.');
            }
            final docs = snapshot.data!.docs;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('Nama')),
                  DataColumn(label: Text('Alamat')),
                  DataColumn(label: Text('Telepon')),
                ],
                rows:
                    docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DataRow(
                        cells: [
                          DataCell(Text(data['id'] ?? '-')),
                          DataCell(Text(data['nama'] ?? '-')),
                          DataCell(Text(data['alamat'] ?? '-')),
                          DataCell(Text(data['telepon'] ?? '-')),
                        ],
                      );
                    }).toList(),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

class _DialogDataBarang extends StatelessWidget {
  const _DialogDataBarang();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Data Barang'),
      content: SizedBox(
        width: 500,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('Barang').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('Tidak ada data barang.');
            }
            final docs = snapshot.data!.docs;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('Nama')),
                  DataColumn(label: Text('Kategori')),
                  DataColumn(label: Text('Satuan')),
                  DataColumn(label: Text('Harga')),
                  DataColumn(label: Text('Stok')),
                  DataColumn(label: Text('Suplier')),
                ],
                rows:
                    docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DataRow(
                        cells: [
                          DataCell(Text(data['id']?.toString() ?? '-')),
                          DataCell(Text(data['nama'] ?? '-')),
                          DataCell(Text(data['kategori'] ?? '-')),
                          DataCell(Text(data['satuan'] ?? '-')),
                          DataCell(Text(data['harga']?.toString() ?? '-')),
                          DataCell(Text(data['stok']?.toString() ?? '-')),
                          DataCell(Text(data['suplier'] ?? '-')),
                        ],
                      );
                    }).toList(),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

// Perbaikan pada _DialogLaporanPenjualan (baris 1874 ke bawah) dan penulisan ExpansionTile (kurung kurawal penutup)

class _DialogLaporanPenjualan extends StatelessWidget {
  const _DialogLaporanPenjualan();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Laporan Penjualan',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      content: SizedBox(
        width: 600,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('LaporanPenjualan')
              .orderBy('tanggal', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('Belum ada laporan penjualan.');
            }
            final docs = snapshot.data!.docs;
            return ListView.builder(
              shrinkWrap: true,
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final tanggal =
                    data['tanggal'] is Timestamp
                        ? (data['tanggal'] as Timestamp).toDate().toString()
                        : (data['tanggal'] ?? '-').toString();
                final total = data['totalPenjualan'] ?? 0;
                final bayar = data['totalTransaksi'] ?? 0;
                final items = data['items'] as List<dynamic>? ?? [];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ExpansionTile(
                    title: Text('Tanggal: $tanggal'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TotalPenjualan: Rp $total'),
                        Text('TotalTransaksi: Rp $bayar'),
                      ],
                    ),
                    children: [
                      const Divider(),
                      ...items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 16,
                          ),
                          child: Text(
                            '- ${item['nama']} x${item['jumlah']} (Suplier: ${item['suplier'] ?? '-'})',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}