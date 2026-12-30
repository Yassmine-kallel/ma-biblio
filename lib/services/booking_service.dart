
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingService {
  final FirebaseFirestore _firestore;

  BookingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Create booking with double booking prevention
  Future<void> createBooking({
    required String clientId,
    required String professionalId,
    required String serviceId,
    required DateTime date,
    required String time,
  }) async {
    final dateKey = '${date.year}-${date.month}-${date.day}';

    final slotId = '${professionalId}_${dateKey}_$time';

    final slotRef =
        _firestore.collection('booking_slots').doc(slotId);

    final reservationRef =
        _firestore.collection('reservations').doc();

    await _firestore.runTransaction((transaction) async {
      final slotSnapshot = await transaction.get(slotRef);

      if (slotSnapshot.exists) {
        throw Exception(
          'This time slot is already booked. Please choose another time.',
        );
      }

      transaction.set(slotRef, {
        'professionalId': professionalId,
        'date': Timestamp.fromDate(date),
        'time': time,
        'reservationId': reservationRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.set(reservationRef, {
        'clientId': clientId,
        'professionalId': professionalId,
        'serviceId': serviceId,
        'date': Timestamp.fromDate(date),
        'time': time,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Cancel booking and release the time slot
  Future<void> cancelBooking(String bookingId) async {
    final reservationRef =
        _firestore.collection('reservations').doc(bookingId);

    await _firestore.runTransaction((transaction) async {
      final reservationSnapshot =
          await transaction.get(reservationRef);

      if (!reservationSnapshot.exists) {
        throw Exception('Reservation not found');
      }

      final data = reservationSnapshot.data()!;

      if (data['status'] != 'pending') {
        throw Exception(
          'Only pending reservations can be cancelled.',
        );
      }

      final professionalId = data['professionalId'];
      final date = (data['date'] as Timestamp).toDate();
      final time = data['time'];

      final dateKey = '${date.year}-${date.month}-${date.day}';

      final slotId = '${professionalId}_${dateKey}_$time';

      final slotRef =
          _firestore.collection('booking_slots').doc(slotId);

      transaction.update(reservationRef, {
        'status': 'cancelled',
      });

      transaction.delete(slotRef);
    });
  }

  // Get client bookings
  Future<QuerySnapshot> getClientBookings(String clientId) async {
    return await _firestore
        .collection('reservations')
        .where('clientId', isEqualTo: clientId)
        .get();
  }
}
