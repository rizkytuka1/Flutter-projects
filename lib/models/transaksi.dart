class Transaksi {
  final String id;
  final DateTime tanggal;
  final String noNota;
  final double total;

  Transaksi({
    required this.id,
    required this.tanggal,
    required this.noNota,
    required this.total,
  });

  // Validasi data transaksi
  bool isValid() {
    // ID transaksi dan nomor nota tidak boleh kosong
    // Total transaksi harus lebih dari 0
    return id.isNotEmpty && noNota.isNotEmpty && total > 0;
  }
}