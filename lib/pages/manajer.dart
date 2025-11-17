import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../pages/laporan_penjualan.dart';

class ManajerPage extends StatelessWidget {
  const ManajerPage({super.key});

  static final TextEditingController _diskonController =
      TextEditingController();

  void _simpanDiskon(BuildContext context, String docId) async {
    int diskon = int.tryParse(_diskonController.text) ?? 0;
    if (diskon < 0) diskon = 0;
    if (diskon > 100) diskon = 100;

    await FirebaseFirestore.instance.collection('Barang').doc(docId).update({
      'diskonPersen': diskon,
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Diskon berhasil diperbarui')));
    _diskonController.clear();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard Manajer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF004aad),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/indomaret.png',
                height: 60,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              const Text(
                'Selamat Datang, Manajer!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004aad),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Anda dapat mengatur diskon untuk barang dan melihat laporan penjualan.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Stok Barang Gudang:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.blue[900],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('Barang')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text('Belum ada data barang di gudang.'),
                      );
                    }
                    final barangList = snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return {
                        'docId': doc.id,
                        'kode': data['id'] ?? '',
                        'nama': data['nama'] ?? '',
                        'stok': data['stok'] ?? 0,
                        'diskonPersen': data['diskonPersen'] ?? 0,
                      };
                    }).toList();

                    return ListView.separated(
                      itemCount: barangList.length,
                      separatorBuilder: (context, i) => const Divider(),
                      itemBuilder: (context, i) {
                        final barang = barangList[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[100],
                            child: Text(
                              barang['kode'].toString().isNotEmpty
                                  ? barang['kode'].toString()[0]
                                  : '-',
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          title: Text('${barang['nama']} (${barang['kode']})'),
                          subtitle: Text(
                            'Stok: ${barang['stok']} | Diskon: ${barang['diskonPersen']}%',
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              _diskonController.text =
                                  barang['diskonPersen'].toString();
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Atur Diskon Barang'),
                                  content: TextField(
                                    controller: _diskonController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Diskon (%)',
                                      hintText: '0-100',
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Batal'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          _simpanDiskon(context, barang['docId']),
                                      child: const Text('Simpan'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[700],
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Atur Diskon'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LaporanPenjualanPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.bar_chart),
                label: const Text('Lihat Laporan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF004aad),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
