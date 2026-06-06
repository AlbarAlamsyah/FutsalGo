import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../model/booking_model.dart';
import '../repository/booking_repository.dart';

class BookingHistoryPage extends StatefulWidget {
  const BookingHistoryPage({super.key});

  @override
  State<BookingHistoryPage> createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  final BookingRepository bookingRepository = BookingRepository();

  late Future<List<BookingModel>> bookingsFuture;

  @override
  void initState() {
    super.initState();
    bookingsFuture = bookingRepository.getMyBookings();
  }

  Future<void> refreshBookings() async {
    setState(() {
      bookingsFuture = bookingRepository.getMyBookings();
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Dikonfirmasi':
        return const Color(0xFF00A86B);
      case 'Selesai':
        return Colors.blue;
      case 'Ditolak':
        return Colors.red;
      case 'Dibatalkan':
        return Colors.grey;
      default:
        return const Color(0xFFF59E0B);
    }
  }

  Widget buildBookingCard(BookingModel booking) {
    final statusColor = getStatusColor(booking.bookingStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.sports_soccer,
                color: Color(0xFF00A86B),
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.fieldName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  booking.bookingStatus,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormatter.formatReadableDate(booking.bookingDate),
                style: const TextStyle(color: Color(0xFF374151)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.access_time, size: 18, color: Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(
                '${booking.startTime} - ${booking.endTime} (${booking.duration} jam)',
                style: const TextStyle(color: Color(0xFF374151)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 18,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.formatRupiah(booking.totalPrice),
                style: const TextStyle(
                  color: Color(0xFF00A86B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${booking.paymentMethod} • ${booking.paymentStatus}',
                  style: const TextStyle(color: Color(0xFF374151)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Riwayat Booking'),
        backgroundColor: const Color(0xFFF8FAFC),
      ),
      body: RefreshIndicator(
        onRefresh: refreshBookings,
        child: FutureBuilder<List<BookingModel>>(
          future: bookingsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  Center(
                    child: Text(
                      'Gagal mengambil riwayat booking:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }

            final bookings = snapshot.data ?? [];

            if (bookings.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  SizedBox(height: 100),
                  Icon(Icons.event_busy, size: 72, color: Color(0xFF9CA3AF)),
                  SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Belum ada riwayat booking',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Booking lapangan dulu untuk melihat riwayat di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(22),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                return buildBookingCard(bookings[index]);
              },
            );
          },
        ),
      ),
    );
  }
}
