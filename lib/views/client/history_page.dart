
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/booking_service.dart';
import '../../models/service.dart';
import '../../services/service_service.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bookingService = BookingService();
    final serviceService = ServiceService();

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .where('clientId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final bookings = snapshot.data?.docs ?? [];

          if (bookings.isEmpty) {
            return const Center(
              child: Text('You have no bookings yet.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final data = booking.data() as Map<String, dynamic>;

              final serviceId = data['serviceId'] ?? '';
              final status = data['status'] ?? 'pending';
              final date = (data['date'] as Timestamp).toDate();
              final time = data['time'] ?? '';

              return FutureBuilder<List<Service>>(
                future: serviceService.getAllServices().first,
                builder: (context, serviceSnapshot) {
                  String serviceName = 'Service';

                  if (serviceSnapshot.hasData) {
                    final matchingServices = serviceSnapshot.data!
                        .where((service) => service.id == serviceId);

                    if (matchingServices.isNotEmpty) {
                      serviceName = matchingServices.first.name;
                    }
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.calendar_month,
                        color: Colors.deepPurple,
                      ),
                      title: Text(serviceName),
                      subtitle: Text(
                        'Date: ${date.day}/${date.month}/${date.year}\n'
                        'Time: $time\n'
                        'Status: $status',
                      ),
                      isThreeLine: true,
                      trailing: status == 'pending'
                          ? IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                color: Colors.red,
                              ),
                              tooltip: 'Cancel booking',
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogContext) {
                                    return AlertDialog(
                                      title: const Text('Cancel Booking'),
                                      content: const Text(
                                        'Are you sure you want to cancel this booking?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(dialogContext, false);
                                          },
                                          child: const Text('No'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(dialogContext, true);
                                          },
                                          child: const Text('Yes, Cancel'),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (confirm == true) {
                                  try {
                                    await bookingService.cancelBooking(
                                      booking.id,
                                    );

                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Booking cancelled'),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                }
                              },
                            )
                          : Text(
                              status.toString().toUpperCase(),
                              style: TextStyle(
                                color: status == 'confirmed'
                                    ? Colors.green
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
