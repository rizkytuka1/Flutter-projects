import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final List<Map<String, dynamic>> laporanPenjualanList = [];

class StrukPage extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final int total;
  final int bayar;
  final int diskonPersen;

  const StrukPage({
    super.key,
    required this.items,
    required this.total,
    required this.bayar,
    this.diskonPersen = 0,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // 🕒 Tambahkan waktu real-time
    final now = DateTime.now();
    // Ubah format tanggal ke 'dd-MM-yyyy'
    String formattedDate = DateFormat('dd-MM-yyyy').format(now);
    String formattedTime = DateFormat('HH:mm:ss').format(now);

    // Hitung subtotal sebelum diskon
    int subtotal = items.fold(0, (sum, item) {
      final hargaAwal = item['harga'] is int ? item['harga'] as int : 0;
      final jumlah = item['jumlah'] is int ? item['jumlah'] as int : 1;
      return sum + hargaAwal * jumlah;
    });

    // Hitung total setelah diskon
    int totalSetelahDiskon = items.fold(0, (sum, item) {
      final hargaDiskon = item['hargaSetelahDiskon'];
      final hargaDiskonInt =
          hargaDiskon is int
              ? hargaDiskon
              : int.tryParse(hargaDiskon?.toString() ?? '') ?? 0;

      final jumlahRaw = item['jumlah'];
      final jumlahInt =
          jumlahRaw is int
              ? jumlahRaw
              : int.tryParse(jumlahRaw?.toString() ?? '') ?? 1;

      return sum + (hargaDiskonInt * jumlahInt);
    });

    int totalDiskon = subtotal - totalSetelahDiskon;
    int kembalian = bayar - totalSetelahDiskon;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Struk Transaksi',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF005BAC),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/indomaret.png', fit: BoxFit.cover),
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Indomaret',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF005BAC),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Jl. Jendral Sudirman No. 13, \nTelp: 021-81338187306',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),

                    // 🕒 Tampilkan tanggal dan waktu transaksi
                    Text(
                      'Tanggal: $formattedDate\nWaktu: $formattedTime',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),

                    const Divider(height: 24, thickness: 1.5),

                    // Daftar barang
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final nama = item['nama'] ?? '-';
                        final kode = item['kode'] ?? '-';
                        final hargaAwal = item['harga'] ?? 0;
                        final diskon = item['diskon'] ?? 0;
                        final hargaDiskon =
                            item['hargaSetelahDiskon'] ?? hargaAwal;
                        final jumlah = item['jumlah'] ?? 1;
                        final suplier =
                            item['suplier'] ?? '-'; // Ambil nama suplier

                        return ListTile(
                          title: Text(nama),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kode: $kode | Diskon: $diskon%',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                'Harga Awal: Rp$hargaAwal',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Suplier: $suplier', // Tampilkan nama suplier di sini
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.teal,
                                ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            'x$jumlah  Rp$hargaDiskon',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),

                    const Divider(height: 24, thickness: 1.5),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(currencyFormatter.format(subtotal)),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Diskon',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Text(
                          '-${currencyFormatter.format(totalDiskon)}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Setelah Diskon',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          currencyFormatter.format(totalSetelahDiskon),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bayar',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(currencyFormatter.format(bayar)),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kembalian',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text(currencyFormatter.format(kembalian)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Terima Kasih Telah Berbelanja\nDi Indomaret',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 16),

                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Kembali ke Kasir'),
                        onPressed: () {
                          // 📝 Tambahkan ke laporan dengan waktu real-time
                          laporanPenjualanList.add({
                            'tanggal': DateFormat(
                              'dd-MM-yyyy HH:mm:ss',
                            ).format(now),
                            'items': items,
                            'total': totalSetelahDiskon,
                            'bayar': bayar,
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF005BAC),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
