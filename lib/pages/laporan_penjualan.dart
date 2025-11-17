import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/laporan_penjualan.dart';
import 'package:intl/intl.dart';

class LaporanPenjualanPage extends StatelessWidget {
  const LaporanPenjualanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Laporan Penjualan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF004aad),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<LaporanPenjualan>>(
        stream: ambilSemuaLaporan(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data laporan penjualan.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }
          final laporanList = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            separatorBuilder: (context, index) => const Divider(),
            itemCount: laporanList.length,
            itemBuilder: (context, index) {
              final laporan = laporanList[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF004aad),
                  child: Text(
                    laporan.kasir.isNotEmpty ? laporan.kasir[0] : '-',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  'Tanggal: ${DateFormat('dd-MM-yyyy HH:mm').format(laporan.tanggal)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Kasir: ${laporan.kasir}\n'
                  'Transaksi: ${laporan.totalTransaksi}',
                ),
                trailing: Text(
                  'Rp${laporan.totalPenjualan}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    fontSize: 16,
                  ),
                ),
                isThreeLine: true,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Detail Struk Belanja'),
                      content: SizedBox(
                        width: 350,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tanggal: ${DateFormat('dd-MM-yyyy HH:mm').format(laporan.tanggal)}'),
                              Text('Kasir: ${laporan.kasir}'),
                              const Divider(),
                              const Text(
                                'Daftar Belanja:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ...laporan.items.map(
                                (item) => ListTile(
                                  dense: true,
                                  title: Text(item['nama'] ?? '-'),
                                  subtitle: Text(
                                    'Kode: ${item['kode'] ?? '-'}',
                                  ),
                                  trailing: Text(
                                    'x${item['jumlah'] ?? 1}  Rp${item['harga'] ?? 0}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(),
                              Text(
                                'Total: Rp${laporan.totalPenjualan}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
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
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Fungsi simpan laporan diperbaiki
Future<void> simpanLaporan(LaporanPenjualan laporan) async {
  await FirebaseFirestore.instance.collection('LaporanPenjualan').add({
    'kasir': laporan.kasir,
    'tanggal': FieldValue.serverTimestamp(),
    'totalTransaksi': laporan.totalTransaksi,
    'totalPenjualan': laporan.totalPenjualan,
    'items': laporan.items,
  });
}

// Stream laporan tetap
Stream<List<LaporanPenjualan>> ambilSemuaLaporan() {
  return FirebaseFirestore.instance
      .collection('LaporanPenjualan')
      .orderBy('tanggal', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final tanggalData = data['tanggal'];
DateTime tanggal;
if (tanggalData is Timestamp) {
  tanggal = tanggalData.toDate();
} else if (tanggalData is String) {
  tanggal = DateTime.tryParse(tanggalData) ?? DateTime.now();
} else {
  tanggal = DateTime.now();
}

          return LaporanPenjualan(
  kasir: data['kasir'] ?? '-',
  tanggal: tanggal,
  totalTransaksi: data['totalTransaksi'] ?? 0,
  totalPenjualan: data['totalPenjualan'] ?? 0,
  items: List<Map<String, dynamic>>.from(data['items'] ?? []),
);

        }).toList();
      });
}
