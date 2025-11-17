class Suplier {
  final String id;
  final String nama;
  final String alamat;
  final String telepon;

  Suplier({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.telepon,
  });

  factory Suplier.fromMap(Map<String, dynamic> map, {String? id}) {
    return Suplier(
      id: id ?? map['id'] ?? '',
      nama: map['nama'] ?? '',
      alamat: map['alamat'] ?? '',
      telepon: map['telepon'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'alamat': alamat,
      'telepon': telepon,
    };
  }
}