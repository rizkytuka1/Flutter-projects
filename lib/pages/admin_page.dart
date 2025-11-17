import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage>
    with SingleTickerProviderStateMixin {
  final CollectionReference _penggunaRef = FirebaseFirestore.instance
      .collection('admin');

  void _showAddStaffDialog() {
    final TextEditingController namaController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController idController = TextEditingController();
    String? selectedRole;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: Colors.white,
                title: const Text(
                  'Tambah Pengguna',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                content: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: idController,
                          decoration: const InputDecoration(
                            labelText: 'ID Pengguna',
                            prefixIcon: Icon(Icons.badge),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Pengguna',
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: const InputDecoration(
                            labelText: 'Tugas',
                            prefixIcon: Icon(Icons.work),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Kasir',
                              child: Text('Kasir'),
                            ),
                            DropdownMenuItem(
                              value: 'Gudang',
                              child: Text('Gudang'),
                            ),
                          ],
                          onChanged: (value) {
                            setStateDialog(() {
                              selectedRole = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (idController.text.isNotEmpty &&
                          namaController.text.isNotEmpty &&
                          emailController.text.isNotEmpty &&
                          selectedRole != null) {
                        await _penggunaRef.add({
                          'id': idController.text,
                          'username': namaController.text,
                          'email': emailController.text,
                          'role': selectedRole!.toLowerCase(),
                          'foto':
                              'https://ui-avatars.com/api/?name=${namaController.text}',
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color indomaretBlue = Color(0xFF004aad);
    const Color indomaretRed = Color(0xFFf30000);

    TextEditingController searchController = TextEditingController();
    ValueNotifier<String> searchValue = ValueNotifier('');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin - Manajemen Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: indomaretBlue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama, email, atau ID...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) => searchValue.value = val.toLowerCase(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  onPressed: _showAddStaffDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Pengguna'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _penggunaRef.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final staffList = snapshot.data?.docs ?? [];

                      return ValueListenableBuilder<String>(
                        valueListenable: searchValue,
                        builder: (context, search, _) {
                          final filteredList =
                              staffList.where((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>? ?? {};
                                final searchText = search.trim();
                                if (searchText.isEmpty) return true;
                                return (data['username'] ?? '')
                                        .toString()
                                        .toLowerCase()
                                        .contains(searchText) ||
                                    (data['email'] ?? '')
                                        .toString()
                                        .toLowerCase()
                                        .contains(searchText) ||
                                    (data['id'] ?? '')
                                        .toString()
                                        .toLowerCase()
                                        .contains(searchText);
                              }).toList();

                          if (filteredList.isEmpty) {
                            return const Center(
                              child: Text('Tidak ada pengguna ditemukan.'),
                            );
                          }

                          return Scrollbar(
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: MaterialStateProperty.all(
                                  indomaretBlue.withOpacity(0.08),
                                ),
                                headingTextStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF004aad),
                                  fontSize: 15,
                                ),
                                dataRowMinHeight: 56,
                                dataRowMaxHeight: 72,
                                columns: const [
                                  DataColumn(
                                    label: Center(child: Text('Foto')),
                                  ),
                                  DataColumn(label: Center(child: Text('ID'))),
                                  DataColumn(
                                    label: Center(child: Text('Nama')),
                                  ),
                                  DataColumn(
                                    label: Center(child: Text('Email')),
                                  ),
                                  DataColumn(
                                    label: Center(child: Text('Role')),
                                  ),
                                  DataColumn(
                                    label: Center(child: Text('Aksi')),
                                  ),
                                ],
                                rows:
                                    filteredList.map((doc) {
                                      final data =
                                          doc.data() as Map<String, dynamic>? ??
                                          {};
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            CircleAvatar(
                                              backgroundImage: NetworkImage(
                                                data['foto'] != null &&
                                                        data['foto'] != ''
                                                    ? data['foto']
                                                    : 'https://ui-avatars.com/api/?name=${data['username'] ?? 'User'}',
                                              ),
                                              radius: 22,
                                            ),
                                          ),
                                          DataCell(
                                            Text(data['id'] ?? 'Tanpa ID'),
                                          ),
                                          DataCell(
                                            Text(
                                              data['username'] ?? 'Tanpa Nama',
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              data['email'] ?? 'Tanpa Email',
                                            ),
                                          ),
                                          DataCell(
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    (data['role'] == 'kasir')
                                                        ? Colors.teal
                                                            .withOpacity(0.13)
                                                        : Colors.orange
                                                            .withOpacity(0.13),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                (data['role'] ?? 'Tanpa Role')
                                                    .toString()
                                                    .toUpperCase(),
                                                style: TextStyle(
                                                  color:
                                                      (data['role'] == 'kasir')
                                                          ? Colors.teal
                                                          : Colors.orange,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                  ),
                                                  tooltip: 'Hapus Pengguna',
                                                  onPressed: () async {
                                                    final confirm = await showDialog<
                                                      bool
                                                    >(
                                                      context: context,
                                                      builder:
                                                          (
                                                            context,
                                                          ) => AlertDialog(
                                                            title: const Text(
                                                              'Konfirmasi Hapus',
                                                            ),
                                                            content: Text(
                                                              'Yakin ingin menghapus pengguna "${data['username'] ?? ''}"?',
                                                            ),
                                                            actions: [
                                                              TextButton(
                                                                onPressed:
                                                                    () => Navigator.pop(
                                                                      context,
                                                                      false,
                                                                    ),
                                                                child:
                                                                    const Text(
                                                                      'Batal',
                                                                    ),
                                                              ),
                                                              ElevatedButton(
                                                                style: ElevatedButton.styleFrom(
                                                                  backgroundColor:
                                                                      indomaretRed,
                                                                ),
                                                                onPressed:
                                                                    () => Navigator.pop(
                                                                      context,
                                                                      true,
                                                                    ),
                                                                child:
                                                                    const Text(
                                                                      'Hapus',
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                    );
                                                    if (confirm == true) {
                                                      await _penggunaRef
                                                          .doc(doc.id)
                                                          .delete();
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
