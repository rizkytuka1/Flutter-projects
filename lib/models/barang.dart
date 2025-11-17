class Barang {
  final String idBarang;
  final String namaBarang;
  final String idKategori;
  final double harga;
  final double diskon; // Hapus = 0.0
  int stok;

  Barang({
    required this.idBarang,
    required this.namaBarang,
    required this.idKategori,
    required this.harga,
    required this.stok,
    this.diskon = 0, // Default diskon 0% jika tidak diisi
  });

  bool isValid() {
    return idBarang.isNotEmpty &&
        namaBarang.isNotEmpty &&
        idKategori.isNotEmpty &&
        harga > 0 &&
        stok >= 0;
  }
}
