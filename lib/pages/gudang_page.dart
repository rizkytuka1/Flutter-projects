import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GudangPage extends StatefulWidget {
  const GudangPage({super.key});

  @override
  State<GudangPage> createState() => _GudangPageState();
}

class _GudangPageState extends State<GudangPage> {
  final CollectionReference _barangRef = FirebaseFirestore.instance.collection(
    'Barang',
  );
  final CollectionReference _suplierRef = FirebaseFirestore.instance.collection(
    'suplier',
  );
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _searchSuplierController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF004AAD), Color(0xFFF30000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // AppBar Custom
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Image.asset('assets/images/indomaret.png', height: 40),
                      const SizedBox(width: 12),
                      const Text(
                        'Sistem - Gudang Indomaret',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004AAD),
                        ),
                      ),
                      const Spacer(),
                      // Hanya tampilkan tombol back
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed:
                            () => Navigator.pushReplacementNamed(
                              context,
                              '/home',
                            ),
                        color: Colors.grey[800],
                      ),
                    ],
                  ),
                ),

                // Body
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/indomaret.png'),
                        alignment: Alignment.bottomRight,
                        fit: BoxFit.contain,
                        opacity: 0.04,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ===================== KOLOM KIRI: BARANG =====================
                        Expanded(
                          flex: 1,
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
                                  const Text(
                                    'Manajemen Barang Gudang',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF004AAD),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _searchController,
                                    style: const TextStyle(color: Colors.black),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.grey[100],
                                      labelText: 'Cari Nama Barang',
                                      prefixIcon: const Icon(Icons.search),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: StreamBuilder<QuerySnapshot>(
                                      stream: _barangRef.snapshots(),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        }
                                        if (!snapshot.hasData ||
                                            snapshot.data!.docs.isEmpty) {
                                          return const Center(
                                            child: Text(
                                              'Tidak ada data barang',
                                            ),
                                          );
                                        }
                                        final docs = snapshot.data!.docs;
                                        final filteredDocs =
                                            _searchController.text.isEmpty
                                                ? docs
                                                : docs.where((doc) {
                                                  final data =
                                                      doc.data()
                                                          as Map<
                                                            String,
                                                            dynamic
                                                          >;
                                                  return data['nama']
                                                      .toString()
                                                      .toLowerCase()
                                                      .contains(
                                                        _searchController.text
                                                            .toLowerCase(),
                                                      );
                                                }).toList();

                                        return SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: DataTable(
                                            columnSpacing: 16,
                                            headingRowColor:
                                                WidgetStateProperty.all(
                                                  const Color(0xFF004AAD),
                                                ),
                                            headingTextStyle: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            columns: const [
                                              DataColumn(label: Text('ID')),
                                              DataColumn(label: Text('Nama')),
                                              DataColumn(
                                                label: Text('Kategori'),
                                              ),
                                              DataColumn(label: Text('Satuan')),
                                              DataColumn(label: Text('Harga')),
                                              DataColumn(label: Text('Stok')),
                                              DataColumn(
                                                label: Text('Suplier'),
                                              ),
                                              DataColumn(label: Text('Aksi')),
                                            ],
                                            rows:
                                                filteredDocs.map((doc) {
                                                  final data =
                                                      doc.data()
                                                          as Map<
                                                            String,
                                                            dynamic
                                                          >;
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(
                                                        Text(data['id'] ?? '-'),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['nama'] ?? '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['kategori'] ??
                                                              '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['satuan'] ?? '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          (data['harga'] ?? 0)
                                                              .toString(),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          (data['stok'] ?? 0)
                                                              .toString(),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['suplier'] ??
                                                              '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Row(
                                                          children: [
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons.edit,
                                                                color:
                                                                    Colors.blue,
                                                              ),
                                                              onPressed:
                                                                  () => _showInputBarangDialog(
                                                                    barang:
                                                                        data,
                                                                    docId:
                                                                        doc.id,
                                                                  ),
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons.delete,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                              onPressed:
                                                                  () =>
                                                                      _barangRef
                                                                          .doc(
                                                                            doc.id,
                                                                          )
                                                                          .delete(),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }).toList(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.add),
                                      label: const Text('Tambah Barang'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFF30000,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      onPressed: () => _showInputBarangDialog(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // ===================== KOLOM KANAN: SUPLIER =====================
                        Expanded(
                          flex: 1,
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
                                    'Manajemen Suplier',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF004AAD),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _searchSuplierController,
                                    style: const TextStyle(color: Colors.black),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.grey[100],
                                      labelText: 'Cari Nama Suplier',
                                      prefixIcon: const Icon(Icons.search),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: StreamBuilder<QuerySnapshot>(
                                      stream: _suplierRef.snapshots(),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        }
                                        if (!snapshot.hasData ||
                                            snapshot.data!.docs.isEmpty) {
                                          return const Center(
                                            child: Text(
                                              'Tidak ada data suplier',
                                            ),
                                          );
                                        }
                                        final docs = snapshot.data!.docs;
                                        final filteredDocs =
                                            _searchSuplierController
                                                    .text
                                                    .isEmpty
                                                ? docs
                                                : docs.where((doc) {
                                                  final data =
                                                      doc.data()
                                                          as Map<
                                                            String,
                                                            dynamic
                                                          >;
                                                  return data['nama']
                                                      .toString()
                                                      .toLowerCase()
                                                      .contains(
                                                        _searchSuplierController
                                                            .text
                                                            .toLowerCase(),
                                                      );
                                                }).toList();

                                        return SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: DataTable(
                                            columnSpacing: 16,
                                            headingRowColor:
                                                WidgetStateProperty.all(
                                                  const Color(0xFF004AAD),
                                                ),
                                            headingTextStyle: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            columns: const [
                                              DataColumn(label: Text('ID')),
                                              DataColumn(label: Text('Nama')),
                                              DataColumn(label: Text('Alamat')),
                                              DataColumn(
                                                label: Text('Telepon'),
                                              ),
                                              DataColumn(label: Text('Aksi')),
                                            ],
                                            rows:
                                                filteredDocs.map((doc) {
                                                  final data =
                                                      doc.data()
                                                          as Map<
                                                            String,
                                                            dynamic
                                                          >;
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(
                                                        Text(data['id'] ?? '-'),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['nama'] ?? '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['alamat'] ?? '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Text(
                                                          data['telepon'] ??
                                                              '-',
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Row(
                                                          children: [
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons.edit,
                                                                color:
                                                                    Colors.blue,
                                                              ),
                                                              onPressed:
                                                                  () => _showInputSuplierDialog(
                                                                    suplier:
                                                                        data,
                                                                    docId:
                                                                        doc.id,
                                                                  ),
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons.delete,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                              onPressed:
                                                                  () =>
                                                                      _suplierRef
                                                                          .doc(
                                                                            doc.id,
                                                                          )
                                                                          .delete(),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }).toList(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.add),
                                      label: const Text('Tambah Suplier'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF004AAD,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          () => _showInputSuplierDialog(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi input dialog
  void _showInputBarangDialog({
    Map<String, dynamic>? barang,
    String? docId,
  }) async {
    final TextEditingController namaController = TextEditingController(
      text: barang?['nama'] ?? '',
    );
    final TextEditingController kategoriController = TextEditingController(
      text: barang?['kategori'] ?? '',
    );
    final TextEditingController satuanController = TextEditingController(
      text: barang?['satuan'] ?? '',
    );
    final TextEditingController stokController = TextEditingController(
      text: barang?['stok']?.toString() ?? '',
    );
    final TextEditingController hargaController = TextEditingController(
      text: barang?['harga']?.toString() ?? '',
    );

    // Ambil daftar suplier dari Firestore
    final suplierSnapshot = await _suplierRef.get();
    final List<String> suplierList =
        suplierSnapshot.docs
            .map(
              (doc) =>
                  (doc.data() as Map<String, dynamic>)['nama']?.toString() ??
                  '',
            )
            .where((nama) => nama.isNotEmpty)
            .toList();

    String? selectedSuplier =
        barang?['suplier'] ??
        (suplierList.isNotEmpty ? suplierList.first : null);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(barang == null ? 'Tambah Barang' : 'Edit Barang'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(labelText: 'Nama Barang'),
                  ),
                  TextField(
                    controller: kategoriController,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                  ),
                  TextField(
                    controller: satuanController,
                    decoration: const InputDecoration(labelText: 'Satuan'),
                  ),
                  TextField(
                    controller: hargaController,
                    decoration: const InputDecoration(labelText: 'Harga'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: stokController,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedSuplier,
                    items:
                        suplierList
                            .map(
                              (nama) => DropdownMenuItem(
                                value: nama,
                                child: Text(nama),
                              ),
                            )
                            .toList(),
                    onChanged: (val) {
                      selectedSuplier = val;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Pilih Suplier',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (namaController.text.isEmpty ||
                      kategoriController.text.isEmpty ||
                      satuanController.text.isEmpty ||
                      stokController.text.isEmpty ||
                      hargaController.text.isEmpty ||
                      selectedSuplier == null) {
                    return;
                  }

                  final newData = {
                    'nama': namaController.text,
                    'kategori': kategoriController.text,
                    'satuan': satuanController.text,
                    'stok': int.tryParse(stokController.text) ?? 0,
                    'harga': int.tryParse(hargaController.text) ?? 0,
                    'suplier': selectedSuplier,
                  };

                  if (docId == null) {
                    tambahBarangDenganIDAutoIncrement(newData);
                  } else {
                    _barangRef.doc(docId).update(newData);
                  }

                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
    );
  }

  // Fungsi tambah barang dengan auto increment ID
  Future<void> tambahBarangDenganIDAutoIncrement(
    Map<String, dynamic> dataBarang,
  ) async {
    try {
      final snapshot =
          await _barangRef.orderBy('id', descending: true).limit(1).get();

      String nextID = 'BRG001';
      if (snapshot.docs.isNotEmpty) {
        final lastID = snapshot.docs.first['id'];
        final numericPart = int.tryParse(lastID.substring(3)) ?? 0;
        final incremented = numericPart + 1;
        nextID = 'BRG${incremented.toString().padLeft(3, '0')}';
      }

      dataBarang['id'] = nextID;

      await _barangRef.add(dataBarang);
      debugPrint('Barang berhasil ditambahkan dengan ID: $nextID');
    } catch (e) {
      debugPrint('❌ Gagal menambahkan barang: $e');
    }
  }

  // Fungsi input dialog untuk Suplier
  void _showInputSuplierDialog({Map<String, dynamic>? suplier, String? docId}) {
    final TextEditingController namaController = TextEditingController(
      text: suplier?['nama'] ?? '',
    );
    final TextEditingController alamatController = TextEditingController(
      text: suplier?['alamat'] ?? '',
    );
    final TextEditingController teleponController = TextEditingController(
      text: suplier?['telepon'] ?? '',
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(suplier == null ? 'Tambah Suplier' : 'Edit Suplier'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Suplier',
                    ),
                  ),
                  TextField(
                    controller: alamatController,
                    decoration: const InputDecoration(labelText: 'Alamat'),
                  ),
                  TextField(
                    controller: teleponController,
                    decoration: const InputDecoration(labelText: 'Telepon'),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (namaController.text.isEmpty ||
                      alamatController.text.isEmpty ||
                      teleponController.text.isEmpty) {
                    return;
                  }

                  final newData = {
                    'nama': namaController.text,
                    'alamat': alamatController.text,
                    'telepon': teleponController.text,
                  };

                  if (docId == null) {
                    await tambahSuplierDenganIDAutoIncrement(newData);
                  } else {
                    await _suplierRef.doc(docId).update(newData);
                  }

                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
    );
  }

  // Fungsi tambah suplier dengan auto increment ID
  Future<void> tambahSuplierDenganIDAutoIncrement(
    Map<String, dynamic> dataSuplier,
  ) async {
    try {
      final snapshot =
          await _suplierRef.orderBy('id', descending: true).limit(1).get();

      String nextID = 'SUP001';
      if (snapshot.docs.isNotEmpty) {
        final lastID = snapshot.docs.first['id'];
        final numericPart = int.tryParse(lastID.substring(3)) ?? 0;
        final incremented = numericPart + 1;
        nextID = 'SUP${incremented.toString().padLeft(3, '0')}';
      }

      dataSuplier['id'] = nextID;

      await _suplierRef.add(dataSuplier);
      debugPrint('Suplier berhasil ditambahkan dengan ID: $nextID');
    } catch (e) {
      debugPrint('❌ Gagal menambahkan suplier: $e');
    }
  }
}
