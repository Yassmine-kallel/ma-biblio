
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> createBooking({
    required String clientId,
    required String professionalId,
    required String serviceId,
    required DateTime date,
    required String time,
  }) async {
    await _firestore.collection('reservations').add({
      'clientId': clientId,
      'professionalId': professionalId,
      'serviceId': serviceId,
      'date': Timestamp.fromDate(date),
      'time': time,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelBooking(String bookingId) async {
    await _firestore
        .collection('reservations')
        .doc(bookingId)
        .update({
      'status': 'cancelled',
    });
  }

  Future<QuerySnapshot> getClientBookings(String clientId) async {
    return await _firestore
        .collection('reservations')
        .where('clientId', isEqualTo: clientId)
        .get();
  }
}
