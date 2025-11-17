import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0054A5),
        title: const Text(
          'Sistem Kasir Indomaret',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
            fontSize: 24,
          ),
        ),
        elevation: 6,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 460,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Icon(Icons.access_time, color: Color(0xFF0054A5)),
                    const SizedBox(width: 8),
                    StreamBuilder<DateTime>(
                      stream: Stream.periodic(
                        const Duration(seconds: 1),
                        (_) => DateTime.now(),
                      ),
                      builder: (context, snapshot) {
                        final now = snapshot.data ?? DateTime.now();
                        final formatted =
                            "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
                        return Text(
                          formatted,
                          style: const TextStyle(
                            color: Color(0xFF0054A5),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.1,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Image.asset(
                    'assets/images/indomaret.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Sistem Kasir Indomaret',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0054A5),
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 1,
                  childAspectRatio: 3.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _AnimatedMenuCard(
                      icon: Icons.admin_panel_settings,
                      label: 'Admin',
                      color: const Color(0xFFE30613),
                      onTap:
                          () => Navigator.pushReplacementNamed(
                            context,
                            '/login',
                            arguments: 'admin',
                          ),
                    ),
                    _AnimatedMenuCard(
                      icon: Icons.point_of_sale,
                      label: 'Kasir',
                      color: const Color(0xFF0054A5),
                      onTap:
                          () => Navigator.pushReplacementNamed(
                            context,
                            '/login',
                            arguments: 'kasir',
                          ),
                    ),
                    _AnimatedMenuCard(
                      icon: Icons.warehouse,
                      label: 'Gudang',
                      color: const Color(0xFFFFD100),
                      onTap:
                          () => Navigator.pushReplacementNamed(
                            context,
                            '/login',
                            arguments: 'gudang',
                          ),
                    ),
                    _AnimatedMenuCard(
                      icon: Icons.manage_accounts,
                      label: 'Manajer',
                      color: const Color(0xFF009688),
                      onTap:
                          () => Navigator.pushReplacementNamed(
                            context,
                            '/login',
                            arguments: 'manajer',
                          ),
                    ),
                    _AnimatedMenuCard(
                      icon: Icons.person_rounded,
                      label: 'Pemilik',
                      color: const Color(0xFF8E24AA),
                      onTap:
                          () => Navigator.pushReplacementNamed(
                            context,
                            '/login',
                            arguments: 'pemilik',
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedMenuCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AnimatedMenuCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_AnimatedMenuCard> createState() => _AnimatedMenuCardState();
}

class _AnimatedMenuCardState extends State<_AnimatedMenuCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) => setState(() => _scale = 0.96);
  void _onTapUp(TapUpDetails details) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.color, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 28, color: widget.color),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: widget.color,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black45),
            ],
          ),
        ),
      ),
    );
  }
}
