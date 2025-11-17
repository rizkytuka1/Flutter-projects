import 'package:cloud_firestore/cloud_firestore.dart';

class LaporanPenjualan {
  final String kasir;
  final int totalTransaksi;
  final int totalPenjualan;
  final List<dynamic> items;
  final DateTime tanggal;

  LaporanPenjualan({
    required this.kasir,
    required this.totalTransaksi,
    required this.totalPenjualan,
    required this.items,
    required this.tanggal,
  });

factory LaporanPenjualan.fromFirestore(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>;
  return LaporanPenjualan(
    kasir: data['kasir'] ?? '',
    tanggal: (data['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
    totalTransaksi: data['totalTransaksi'] ?? 0,
    totalPenjualan: data['totalPenjualan'] ?? 0,
    items: List<Map<String, dynamic>>.from(data['items'] ?? []),
  );
}



}
