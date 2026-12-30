
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingService {
  final FirebaseFirestore _firestore;

  BookingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  String _getSlotId(String professionalId, DateTime date, String time) {
    final dateKey = '${date.year}-${date.month}-${date.day}';
    return '${professionalId}_${dateKey}_$time';
  }

  // Create booking with double booking prevention
  Future<void> createBooking({
    required String clientId,
    required String professionalId,
    required String serviceId,
    required DateTime date,
    required String time,
  }) async {
    final slotId = _getSlotId(professionalId, date, time);

    final slotRef = _firestore.collection('booking_slots').doc(slotId);
    final reservationRef = _firestore.collection('reservations').doc();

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

  // Update an existing booking
  Future<void> updateBooking({
    required String bookingId,
    required String clientId,
    required String professionalId,
    required String serviceId,
    required DateTime date,
    required String time,
  }) async {
    final reservationRef =
        _firestore.collection('reservations').doc(bookingId);

    final newSlotId = _getSlotId(professionalId, date, time);
    final newSlotRef =
        _firestore.collection('booking_slots').doc(newSlotId);

    await _firestore.runTransaction((transaction) async {
      final reservationSnapshot =
          await transaction.get(reservationRef);

      if (!reservationSnapshot.exists) {
        throw Exception('Reservation not found.');
      }

      final data = reservationSnapshot.data()!;

      if (data['clientId'] != clientId) {
        throw Exception('You cannot modify this reservation.');
      }

      if (data['status'] != 'pending') {
        throw Exception('Only pending reservations can be modified.');
      }

      final oldProfessionalId = data['professionalId'] as String;
      final oldDate = (data['date'] as Timestamp).toDate();
      final oldTime = data['time'] as String;

      final oldSlotId =
          _getSlotId(oldProfessionalId, oldDate, oldTime);

      final oldSlotRef =
          _firestore.collection('booking_slots').doc(oldSlotId);

      // Keep the current slot if the date, time and professional are unchanged.
      if (oldSlotId == newSlotId) {
        transaction.update(reservationRef, {
          'serviceId': serviceId,
          'professionalId': professionalId,
          'date': Timestamp.fromDate(date),
          'time': time,
        });
        return;
      }

      // Read both slots before making any transaction writes.
      final newSlotSnapshot = await transaction.get(newSlotRef);
      await transaction.get(oldSlotRef);

      if (newSlotSnapshot.exists) {
        throw Exception(
          'This time slot is already booked. Please choose another time.',
        );
      }

      transaction.delete(oldSlotRef);

      transaction.set(newSlotRef, {
        'professionalId': professionalId,
        'date': Timestamp.fromDate(date),
        'time': time,
        'reservationId': bookingId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.update(reservationRef, {
        'serviceId': serviceId,
        'professionalId': professionalId,
        'date': Timestamp.fromDate(date),
        'time': time,
        'status': 'pending',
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

      final slotId = _getSlotId(professionalId, date, time);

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
