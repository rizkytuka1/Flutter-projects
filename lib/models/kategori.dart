class Kategori {
  final String namaKategori;
  final String deskripsi;

  Kategori({required this.namaKategori, required this.deskripsi});

  // Validasi data kategori
  bool isValid() {
    return namaKategori.isNotEmpty && deskripsi.isNotEmpty;
  }
}