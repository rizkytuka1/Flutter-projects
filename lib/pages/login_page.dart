import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  final String role;
  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final id = _idController.text.trim();

    try {
      // Pilih koleksi sesuai role
      final roleLower = widget.role.toLowerCase();
      final String collectionName =
          (roleLower == 'kasir' || roleLower == 'gudang') ? 'admin' : 'login';

      final snapshot =
          await FirebaseFirestore.instance
              .collection(collectionName)
              .where('username', isEqualTo: username)
              .where('id', isEqualTo: id)
              .get();

      if (snapshot.docs.isNotEmpty) {
        // Role diambil dari widget.role (pilihan di HomePage)
        final role = widget.role.toLowerCase();

        // Navigasi sesuai role yang dipilih di HomePage
        if (role == 'admin') {
          Navigator.pushReplacementNamed(context, '/admin');
        } else if (role == 'kasir') {
          Navigator.pushReplacementNamed(context, '/kasir');
        } else if (role == 'gudang') {
          Navigator.pushReplacementNamed(context, '/gudang');
        } else if (role == 'manajer') {
          Navigator.pushReplacementNamed(context, '/manajer');
        } else if (role == 'pemilik') {
          Navigator.pushReplacementNamed(context, '/pemilik');
        } else {
          _showErrorDialog('Role tidak dikenali!');
        }
      } else {
        _showErrorDialog('Username atau ID salah!');
      }
    } catch (e) {
      _showErrorDialog('Terjadi kesalahan: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Login Gagal'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  Widget _gap() => const SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      body: Form(
        key: _formKey,
        child: Center(
          child: Card(
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(32.0),
              constraints: const BoxConstraints(maxWidth: 350),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo Indomaret
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: Image.asset(
                        'assets/images/indomaret.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    _gap(),
                    Text(
                      "Login ${widget.role[0].toUpperCase() + widget.role.substring(1)}",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF005BAC),
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Masukkan Nama dan ID Pengguna untuk melanjutkan.",
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _gap(),
                    TextFormField(
                      controller: _usernameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Nama Pengguna',
                        hintText: 'Masukkan nama pengguna',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    _gap(),
                    TextFormField(
                      controller: _idController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ID Pengguna tidak boleh kosong';
                        }
                        return null;
                      },
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'ID Pengguna',
                        hintText: 'Masukkan ID pengguna',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    _gap(),
                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: (value) async {
                        if (value == null) return;
                        setState(() {
                          _rememberMe = value;
                        });
                        if (value) {
                          // Pilih koleksi sesuai role
                          final roleLower = widget.role.toLowerCase();
                          final String collectionName =
                              (roleLower == 'kasir' || roleLower == 'gudang')
                                  ? 'admin'
                                  : 'login';

                          final snapshot =
                              await FirebaseFirestore.instance
                                  .collection(collectionName)
                                  .where(
                                    'role',
                                    isEqualTo: widget.role.toLowerCase(),
                                  )
                                  .limit(1)
                                  .get();
                          if (snapshot.docs.isNotEmpty) {
                            final data = snapshot.docs.first.data();
                            setState(() {
                              _usernameController.text = data['username'] ?? '';
                              _idController.text = data['id'] ?? '';
                            });
                          }
                        } else {
                          // Kosongkan field jika tidak ingin diingat
                          setState(() {
                            _usernameController.clear();
                            _idController.clear();
                          });
                        }
                      },
                      title: const Text('Ingat saya'),
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                      contentPadding: const EdgeInsets.all(0),
                    ),
                    _gap(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: null),
                        child: const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState?.validate() ?? false) {
                            _login();
                          }
                        },
                      ),
                    ),
                    _gap(),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF005EB8),
                      ),
                      label: const Text(
                        'Kembali',
                        style: TextStyle(color: Color(0xFF005EB8)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
