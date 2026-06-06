import 'package:flutter/material.dart';

import '../../../shared/widgets/field_card.dart';
import '../../auth/repository/auth_repository.dart';
import '../../auth/view/login_page.dart';
import '../../field/model/field_model.dart';
import '../../field/repository/field_repository.dart';
import '../../field/view/field_detail_page.dart';
import '../../booking/view/booking_history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FieldRepository fieldRepository = FieldRepository();

  late Future<List<FieldModel>> fieldsFuture;

  @override
  void initState() {
    super.initState();
    fieldsFuture = fieldRepository.getFields();
  }

  Future<void> _refreshFields() async {
    setState(() {
      fieldsFuture = fieldRepository.getFields();
    });
  }

  Future<void> _logout() async {
    await AuthRepository().logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _goToDetail(FieldModel field) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FieldDetailPage(field: field)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text(
          'FutsalGo',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Riwayat Booking',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookingHistoryPage()),
              );
            },
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFields,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text(
              'Halo, Selamat Datang 👋',
              style: TextStyle(fontSize: 15, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Mau main futsal\ndi mana hari ini?',
              style: TextStyle(
                fontSize: 28,
                height: 1.25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Row(
                children: [
                  Icon(Icons.sports_soccer, color: Colors.white, size: 48),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Booking lapangan favorit kamu dengan cepat dan mudah.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Lapangan Tersedia',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 16),

            FutureBuilder<List<FieldModel>>(
              future: fieldsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text(
                        'Gagal mengambil data lapangan:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final fields = snapshot.data ?? [];

                if (fields.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text(
                        'Belum ada data lapangan.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return Column(
                  children: fields.map((field) {
                    return FieldCard(
                      field: field,
                      onTap: () => _goToDetail(field),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
