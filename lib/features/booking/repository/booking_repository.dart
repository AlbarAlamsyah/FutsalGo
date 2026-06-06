import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../model/booking_model.dart';

class BookingRepository {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> _getUserName(String uid) async {
    final snapshot = await _database.child('users').child(uid).get();

    if (!snapshot.exists) {
      return 'User';
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    return data['name'] ?? 'User';
  }

  Future<void> createBooking({
    required String fieldId,
    required String fieldName,
    required String bookingDate,
    required String startTime,
    required String endTime,
    required int duration,
    required int totalPrice,
    required String paymentMethod,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login');
    }

    final bookingRef = _database.child('bookings').push();
    final bookingId = bookingRef.key!;

    final userName = await _getUserName(user.uid);

    final booking = BookingModel(
      id: bookingId,
      userId: user.uid,
      userName: userName,
      fieldId: fieldId,
      fieldName: fieldName,
      bookingDate: bookingDate,
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      totalPrice: totalPrice,
      paymentMethod: paymentMethod,
      paymentStatus: 'Belum Dibayar',
      bookingStatus: 'Menunggu Konfirmasi',
      createdAt: DateTime.now().toIso8601String(),
    );

    await bookingRef.set(booking.toMap());
  }

  Future<List<BookingModel>> getMyBookings() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login');
    }

    final snapshot = await _database.child('bookings').get();

    if (!snapshot.exists) {
      return [];
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    final List<BookingModel> bookings = [];

    data.forEach((key, value) {
      final booking = BookingModel.fromMap(
        key.toString(),
        value as Map<dynamic, dynamic>,
      );

      if (booking.userId == user.uid) {
        bookings.add(booking);
      }
    });

    bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return bookings;
  }
}
