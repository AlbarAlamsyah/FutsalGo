import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../field/model/field_model.dart';
import '../repository/booking_repository.dart';
import 'booking_history_page.dart';

class BookingPage extends StatefulWidget {
  final FieldModel field;

  const BookingPage({super.key, required this.field});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final BookingRepository bookingRepository = BookingRepository();

  DateTime selectedDate = DateTime.now();
  String selectedStartTime = '18:00';
  int selectedDuration = 1;
  String selectedPaymentMethod = 'Bayar di Tempat';

  bool isLoading = false;

  final List<String> timeSlots = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
    '21:00',
    '22:00',
  ];

  final List<int> durations = [1, 2, 3];

  int get totalPrice {
    return widget.field.pricePerHour * selectedDuration;
  }

  String get endTime {
    final startHour = int.parse(selectedStartTime.split(':')[0]);
    final endHour = startHour + selectedDuration;
    return '${endHour.toString().padLeft(2, '0')}:00';
  }

  Future<void> pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  Future<void> submitBooking() async {
    setState(() {
      isLoading = true;
    });

    try {
      await bookingRepository.createBooking(
        fieldId: widget.field.id,
        fieldName: widget.field.name,
        bookingDate: DateFormatter.formatDate(selectedDate),
        startTime: selectedStartTime,
        endTime: endTime,
        duration: selectedDuration,
        totalPrice: totalPrice,
        paymentMethod: selectedPaymentMethod,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dibuat'),
          backgroundColor: Color(0xFF00A86B),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const BookingHistoryPage()),
        (route) => route.isFirst,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking gagal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
    );
  }

  Widget buildOptionChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A86B) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00A86B)
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF374151),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isTotal
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal
                  ? const Color(0xFF00A86B)
                  : const Color(0xFF111827),
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingDate = DateFormatter.formatDate(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Booking Lapangan'),
        backgroundColor: const Color(0xFFF8FAFC),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.sports_soccer,
                    color: Color(0xFF00A86B),
                    size: 38,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.field.name,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.field.type} • ${CurrencyFormatter.formatRupiah(widget.field.pricePerHour)} / jam',
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            buildSectionTitle('Pilih Tanggal'),
            InkWell(
              onTap: pickDate,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, color: Color(0xFF00A86B)),
                    const SizedBox(width: 12),
                    Text(
                      bookingDate,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),

            buildSectionTitle('Pilih Jam Mulai'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: timeSlots.map((time) {
                return buildOptionChip(
                  label: time,
                  isSelected: selectedStartTime == time,
                  onTap: () {
                    setState(() {
                      selectedStartTime = time;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 26),

            buildSectionTitle('Durasi'),
            Wrap(
              spacing: 10,
              children: durations.map((duration) {
                return buildOptionChip(
                  label: '$duration Jam',
                  isSelected: selectedDuration == duration,
                  onTap: () {
                    setState(() {
                      selectedDuration = duration;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 26),

            buildSectionTitle('Metode Pembayaran'),
            Column(
              children: [
                RadioListTile<String>(
                  value: 'Bayar di Tempat',
                  groupValue: selectedPaymentMethod,
                  onChanged: (value) {
                    setState(() {
                      selectedPaymentMethod = value!;
                    });
                  },
                  title: const Text('Bayar di Tempat'),
                  activeColor: const Color(0xFF00A86B),
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                const SizedBox(height: 10),
                RadioListTile<String>(
                  value: 'Transfer Bank Simulasi',
                  groupValue: selectedPaymentMethod,
                  onChanged: (value) {
                    setState(() {
                      selectedPaymentMethod = value!;
                    });
                  },
                  title: const Text('Transfer Bank Simulasi'),
                  activeColor: const Color(0xFF00A86B),
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionTitle('Ringkasan Booking'),
                  buildSummaryRow('Lapangan', widget.field.name),
                  buildSummaryRow('Tanggal', bookingDate),
                  buildSummaryRow('Jam', '$selectedStartTime - $endTime'),
                  buildSummaryRow('Durasi', '$selectedDuration Jam'),
                  buildSummaryRow('Pembayaran', selectedPaymentMethod),
                  const Divider(height: 28),
                  buildSummaryRow(
                    'Total Bayar',
                    CurrencyFormatter.formatRupiah(totalPrice),
                    isTotal: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A86B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Konfirmasi Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
