
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationsPage extends StatelessWidget {
  const ReservationsPage({super.key});

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> updateStatus(
    String reservationId,
    String newStatus,
  ) async {
    final reservationRef =
        _firestore.collection('reservations').doc(reservationId);

    await _firestore.runTransaction((transaction) async {
      final reservationSnapshot =
          await transaction.get(reservationRef);

      if (!reservationSnapshot.exists) {
        throw Exception('Reservation not found.');
      }

      final data = reservationSnapshot.data()!;

      if (data['status'] != 'pending') {
        throw Exception('This reservation is no longer pending.');
      }

      if (newStatus == 'rejected') {
        final professionalId = data['professionalId'];
        final date = (data['date'] as Timestamp).toDate();
        final time = data['time'];

        final dateKey =
            '${date.year}-${date.month}-${date.day}';

        final slotId =
            '${professionalId}_${dateKey}_$time';

        final slotRef =
            _firestore.collection('booking_slots').doc(slotId);

        final slotSnapshot = await transaction.get(slotRef);

        transaction.update(reservationRef, {
          'status': 'rejected',
        });

        if (slotSnapshot.exists &&
            slotSnapshot.data()?['reservationId'] ==
                reservationId) {
          transaction.delete(slotRef);
        }
      } else if (newStatus == 'confirmed') {
        transaction.update(reservationRef, {
          'status': 'confirmed',
        });
      } else {
        throw Exception('Invalid reservation status.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reservations'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('reservations')
            .where(
              'professionalId',
              isEqualTo: user.uid,
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No reservations yet'),
            );
          }

          final reservations = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];

              final data =
                  reservation.data() as Map<String, dynamic>;

              final serviceId = data['serviceId'] ?? '';
              final clientId = data['clientId'] ?? '';
              final status = data['status'] ?? 'pending';
              final time = data['time'] ?? '';

              DateTime date = DateTime.now();

              if (data['date'] is Timestamp) {
                date = (data['date'] as Timestamp).toDate();
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<DocumentSnapshot>(
                        future: _firestore
                            .collection('services')
                            .doc(serviceId)
                            .get(),
                        builder: (context, serviceSnapshot) {
                          String serviceName = 'Service';

                          if (serviceSnapshot.hasData &&
                              serviceSnapshot.data!.exists) {
                            final serviceData =
                                serviceSnapshot.data!.data()
                                    as Map<String, dynamic>;

                            serviceName =
                                serviceData['name'] ?? 'Service';
                          }

                          return Text(
                            serviceName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Date: ${date.day}/${date.month}/${date.year}',
                      ),

                      Text('Time: $time'),

                      FutureBuilder<DocumentSnapshot>(
                        future: _firestore
                            .collection('users')
                            .doc(clientId)
                            .get(),
                        builder: (context, clientSnapshot) {
                          String clientName = 'Client';

                          if (clientSnapshot.hasData &&
                              clientSnapshot.data!.exists) {
                            final clientData =
                                clientSnapshot.data!.data()
                                    as Map<String, dynamic>;

                            clientName =
                                clientData['name'] ?? 'Client';
                          }

                          return Text('Client: $clientName');
                        },
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Status: ${status.toString().toUpperCase()}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: status == 'confirmed'
                              ? Colors.green
                              : status == 'rejected'
                                  ? Colors.red
                                  : status == 'cancelled'
                                      ? Colors.grey
                                      : Colors.orange,
                        ),
                      ),

                      if (status == 'pending') ...[
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  try {
                                    await updateStatus(
                                      reservation.id,
                                      'confirmed',
                                    );

                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Reservation confirmed!',
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Confirm'),
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  try {
                                    await updateStatus(
                                      reservation.id,
                                      'rejected',
                                    );

                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Reservation rejected! Time slot released.',
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
