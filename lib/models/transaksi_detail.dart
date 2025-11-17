class TransaksiDetail {
  final String idTransaksi;
  final String idBarang;
  final int jumlahBarang;
  final double hargaBarang;

  TransaksiDetail({
    required this.idTransaksi,
    required this.idBarang,
    required this.jumlahBarang,
    required this.hargaBarang,
  });

  // Validasi data transaksi detail
  bool isValid() {
    // ID transaksi dan ID barang tidak boleh kosong
    // Jumlah barang harus lebih dari 0, harga barang harus lebih dari 0
    return idTransaksi.isNotEmpty &&
        idBarang.isNotEmpty &&
        jumlahBarang > 0 &&
        hargaBarang > 0;
  }

  // Hitung subtotal
  double get subTotal => jumlahBarang * hargaBarang;
}