import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'struk_page.dart';
import 'package:intl/intl.dart';

class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _bayarController = TextEditingController();

  final List<Map<String, dynamic>> _cart = [];
  List<Map<String, dynamic>> _allItems = [];
  int _total = 0;
  int _uangBayar = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBarangSekali();
  }

  Future<void> _fetchBarangSekali() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('Barang').get();
      final items =
          snapshot.docs.map((doc) {
            final data = doc.data();
            final hargaAwal = int.tryParse(data['harga'].toString()) ?? 0;
            final diskonPersen =
                (data['diskonPersen'] ?? 0) is int
                    ? data['diskonPersen']
                    : int.tryParse(data['diskonPersen'].toString()) ?? 0;

            final hargaDiskonFirestore = data['hargaSetelahDiskon'];
            int hargaSetelahDiskon;
            if (hargaDiskonFirestore != null) {
              hargaSetelahDiskon =
                  int.tryParse(hargaDiskonFirestore.toString()) ??
                  (hargaAwal - ((hargaAwal * diskonPersen) ~/ 100));
            } else {
              hargaSetelahDiskon =
                  hargaAwal - ((hargaAwal * diskonPersen) ~/ 100);
            }

            return {
              'kode': data['id'] ?? '',
              'nama': data['nama'] ?? '',
              'harga': hargaAwal,
              'diskon': diskonPersen,
              'hargaSetelahDiskon': hargaSetelahDiskon,
              'hargaModal': data['hargaBeli'] ?? 0,
              'suplier': data['suplier'] ?? '-', // Tambahkan ini
            };
          }).toList();

      setState(() {
        _allItems = items;
        _loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error fetch barang: $e');
    }
  }

  void _tambahOtomatisJikaKodeValid(String kode) {
    final barang = _allItems.firstWhere(
      (item) => item['kode'].toString().toLowerCase() == kode,
      orElse: () => {},
    );
    if (barang.isNotEmpty) {
      setState(() {
        final index = _cart.indexWhere((e) => e['kode'] == barang['kode']);
        final hargaSetelahDiskon =
            barang['hargaSetelahDiskon'] ?? barang['harga'];

        if (index != -1) {
          _cart[index]['jumlah'] = (_cart[index]['jumlah'] ?? 1) + 1;
        } else {
          _cart.add({
            ...barang,
            'hargaSetelahDiskon': hargaSetelahDiskon,
            'jumlah': 1,
          });
        }
        _hitungTotal();
        _kodeController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${barang['nama']} ditambahkan ke keranjang')),
      );
    }
  }

  void _hapusDariKeranjang(int index) {
    setState(() {
      _cart.removeAt(index);
      _hitungTotal();
    });
  }

  void _hitungTotal() {
    _total = _cart.fold(0, (sum, item) {
      int harga =
          (item['hargaSetelahDiskon'] is int)
              ? item['hargaSetelahDiskon']
              : int.tryParse(item['hargaSetelahDiskon'].toString()) ?? 0;

      int qty =
          (item['jumlah'] is int)
              ? item['jumlah']
              : int.tryParse(item['jumlah'].toString()) ?? 1;

      return sum + (harga * qty);
    });
  }

  void _hitungKembalian() {
    setState(() {
      _uangBayar = int.tryParse(_bayarController.text) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final input = _kodeController.text.trim().toLowerCase();
    List<Map<String, dynamic>> filteredItems =
        input.isEmpty
            ? []
            : _allItems
                .where(
                  (item) =>
                      item['kode'].toString().toLowerCase().contains(input),
                )
                .toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.access_time, color: Colors.white),
            const SizedBox(width: 8),
            StreamBuilder<DateTime>(
              stream: Stream.periodic(
                const Duration(seconds: 1),
                (_) => DateTime.now(),
              ),
              builder: (context, snapshot) {
                final now = snapshot.data ?? DateTime.now();
                final formatted =
                    "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
                return Text(
                  'Kasir Indomaret - $formatted',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ],
        ),
        backgroundColor: const Color(0xFF005BAC),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/indomaret.png', fit: BoxFit.cover),
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 900,
                        maxHeight: 700,
                      ),
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 16),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(
                                width: 1,
                              ), // Placeholder agar judul tetap rata kiri jika ingin
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  icon: const Icon(
                                    Icons.home,
                                    color: Color(0xFF005BAC),
                                  ),
                                  label: const Text(
                                    'Kembali ke Menu Awal',
                                    style: TextStyle(
                                      color: Color(0xFF005BAC),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      '/home',
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ➡️ Kolom Input & Keranjang
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Input Kode Barang',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Color(0xFF005BAC),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      TextField(
                                        controller: _kodeController,
                                        decoration: InputDecoration(
                                          labelText: 'Kode Barang',
                                          prefixIcon: const Icon(Icons.qr_code),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          setState(() {});
                                          if (val.trim().length == 6) {
                                            _tambahOtomatisJikaKodeValid(
                                              val.trim().toLowerCase(),
                                            );
                                          }
                                        },
                                      ),
                                      if (filteredItems.isNotEmpty)
                                        Container(
                                          constraints: const BoxConstraints(
                                            maxHeight: 180,
                                          ),
                                          margin: const EdgeInsets.only(top: 8),
                                          child: ListView.builder(
                                            itemCount: filteredItems.length,
                                            itemBuilder: (context, idx) {
                                              final item = filteredItems[idx];
                                              return ListTile(
                                                title: Text(
                                                  '${item['kode']} - ${item['nama']}',
                                                ),
                                                subtitle: Text(
                                                  'Harga: Rp ${item['harga']} | Diskon: ${item['diskon']}%',
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Keranjang',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF005BAC),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        color: const Color(0xFF005BAC),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        child: Row(
                                          children: const [
                                            Expanded(
                                              child: Text(
                                                'Nama Barang',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'Harga Diskon',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'Jumlah',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: _cart.length,
                                          itemBuilder: (context, index) {
                                            final item = _cart[index];
                                            final hargaDiskon =
                                                item['hargaSetelahDiskon'] ??
                                                item['harga'];
                                            final hargaModal =
                                                item['harga'] ?? 0;
                                            final suplier =
                                                item['suplier'] ?? '-';
                                            return Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 2,
                                                  ),
                                              padding: const EdgeInsets.all(8),
                                              color: Colors.blue.shade50,
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(item['nama']),
                                                        Text(
                                                          'Suplier: $suplier', // Tampilkan nama suplier di sini
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    Colors.teal,
                                                              ),
                                                        ),
                                                        Text(
                                                          'Diskon: ${item['diskon']}% | Harga: Rp $hargaDiskon',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                        ),
                                                        Text(
                                                          'Harga Modal: Rp $hargaModal',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      'Rp $hargaDiskon',
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      '${item['jumlah']}',
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.delete,
                                                      color: Colors.red,
                                                    ),
                                                    onPressed:
                                                        () =>
                                                            _hapusDariKeranjang(
                                                              index,
                                                            ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                // ➡️ Kolom Pembayaran
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total: Rp $_total',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF005BAC),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _bayarController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText: 'Uang Bayar',
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onChanged: (_) => _hitungKembalian(),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Kembalian: Rp ${_uangBayar - _total}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                      const Spacer(),
                                      ElevatedButton(
                                        onPressed:
                                            _uangBayar >= _total &&
                                                    _cart.isNotEmpty
                                                ? () async {
                                                  final now = DateTime.now();
                                                  final formattedDateTime =
                                                      DateFormat(
                                                        'yyyy-MM-dd HH:mm:ss',
                                                      ).format(now);

                                                  await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) => StrukPage(
                                                            items: List<
                                                              Map<
                                                                String,
                                                                dynamic
                                                              >
                                                            >.from(_cart),
                                                            total: _total,
                                                            bayar: _uangBayar,
                                                            diskonPersen: 0,
                                                          ),
                                                    ),
                                                  );

                                                  await FirebaseFirestore
                                                      .instance
                                                      .collection(
                                                        'LaporanPenjualan',
                                                      )
                                                      .add({
                                                        'kasir': 'Kasir A',
                                                        'tanggal':
                                                            formattedDateTime,
                                                        'totalTransaksi':
                                                            _cart.length,
                                                        'totalPenjualan':
                                                            _total,
                                                        'items': _cart,
                                                        'waktuTimestamp':
                                                            Timestamp.now(),
                                                      });

                                                  setState(() {
                                                    _cart.clear();
                                                    _total = 0;
                                                    _bayarController.clear();
                                                    _uangBayar = 0;
                                                  });
                                                }
                                                : null,
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 40,
                                            vertical: 16,
                                          ),
                                          backgroundColor: const Color(
                                            0xFF005BAC,
                                          ),
                                          foregroundColor: Colors.white,
                                          disabledBackgroundColor:
                                              Colors.grey.shade300,
                                        ),
                                        child: const Text(
                                          'Bayar',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
