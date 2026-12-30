
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:service_booking/services/booking_service.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late BookingService bookingService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    bookingService = BookingService(firestore: fakeFirestore);
  });

  test('Create booking successfully', () async {
    final date = DateTime(2027, 1, 10);

    await bookingService.createBooking(
      clientId: 'client1',
      professionalId: 'pro1',
      serviceId: 'service1',
      date: date,
      time: '10:00',
    );

    final reservations = await fakeFirestore
        .collection('reservations')
        .get();

    expect(reservations.docs.length, 1);
    expect(reservations.docs.first['clientId'], 'client1');
    expect(reservations.docs.first['professionalId'], 'pro1');
    expect(reservations.docs.first['serviceId'], 'service1');
    expect(reservations.docs.first['status'], 'pending');
  });

  test('Prevent double booking', () async {
    final date = DateTime(2027, 1, 10);

    await bookingService.createBooking(
      clientId: 'client1',
      professionalId: 'pro1',
      serviceId: 'service1',
      date: date,
      time: '10:00',
    );

    await expectLater(
      bookingService.createBooking(
        clientId: 'client2',
        professionalId: 'pro1',
        serviceId: 'service2',
        date: date,
        time: '10:00',
      ),
      throwsException,
    );

    final reservations = await fakeFirestore
        .collection('reservations')
        .get();

    expect(reservations.docs.length, 1);
  });
}
