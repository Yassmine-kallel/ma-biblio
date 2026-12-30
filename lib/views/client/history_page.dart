
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/booking_service.dart';
import '../../models/service.dart';
import '../../services/service_service.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  Future<void> editBooking(
    BuildContext context,
    String bookingId,
    Map<String, dynamic> data,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final professionalId = data['professionalId'] as String;
    final serviceId = data['serviceId'] as String;
    final oldDate = (data['date'] as Timestamp).toDate();
    final oldTime = data['time'] as String;

    try {
      final schedule = await FirebaseFirestore.instance
          .collection('schedules')
          .doc(professionalId)
          .get();

      final availableTimes = List<String>.from(
        schedule.data()?['availableTimes'] ?? [],
      );

      if (!context.mounted) return;

      if (availableTimes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No available times for this professional.',
            ),
          ),
        );
        return;
      }

      // Use one consistent date without time.
      final today = DateUtils.dateOnly(DateTime.now());
      final oldDateOnly = DateUtils.dateOnly(oldDate);

      DateTime selectedDate =
          oldDateOnly.isBefore(today) ? today : oldDateOnly;

      String? selectedTime = availableTimes.contains(oldTime)
          ? oldTime
          : null;

      await showDialog(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Modify Booking'),
                content: SizedBox(
                  width: 350,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose a new date:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        CalendarDatePicker(
                          initialDate: selectedDate,
                          firstDate: today,
                          lastDate: today.add(
                            const Duration(days: 365),
                          ),
                          onDateChanged: (date) {
                            setDialogState(() {
                              selectedDate =
                                  DateUtils.dateOnly(date);
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Choose a new time:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableTimes.map((time) {
                            return ChoiceChip(
                              label: Text(time),
                              selected: selectedTime == time,
                              onSelected: isSaving
                                  ? null
                                  : (selected) {
                                      setDialogState(() {
                                        selectedTime =
                                            selected ? time : null;
                                      });
                                    },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: selectedTime == null || isSaving
                        ? null
                        : () async {
                            setDialogState(() {
                              isSaving = true;
                            });

                            try {
                              await BookingService().updateBooking(
                                bookingId: bookingId,
                                clientId: user.uid,
                                professionalId: professionalId,
                                serviceId: serviceId,
                                date: selectedDate,
                                time: selectedTime!,
                              );

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Booking updated successfully!',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() {
                                isSaving = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: $e'),
                                ),
                              );
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              );
            },
          );
        },
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> cancelBooking(
    BuildContext context,
    String bookingId,
  ) async {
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
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await BookingService().cancelBooking(bookingId);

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
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final serviceService = ServiceService();

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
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
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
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
              final data =
                  booking.data() as Map<String, dynamic>;

              final serviceId = data['serviceId'] ?? '';
              final status = data['status'] ?? 'pending';
              final date =
                  (data['date'] as Timestamp).toDate();
              final time = data['time'] ?? '';

              return FutureBuilder<List<Service>>(
                future: serviceService.getAllServices().first,
                builder: (context, serviceSnapshot) {
                  String serviceName = 'Service';

                  if (serviceSnapshot.hasData) {
                    final matchingServices =
                        serviceSnapshot.data!
                            .where((service) =>
                                service.id == serviceId);

                    if (matchingServices.isNotEmpty) {
                      serviceName =
                          matchingServices.first.name;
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
                          ? Wrap(
                              spacing: 0,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.deepPurple,
                                  ),
                                  tooltip: 'Modify booking',
                                  onPressed: () {
                                    editBooking(
                                      context,
                                      booking.id,
                                      data,
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.red,
                                  ),
                                  tooltip: 'Cancel booking',
                                  onPressed: () {
                                    cancelBooking(
                                      context,
                                      booking.id,
                                    );
                                  },
                                ),
                              ],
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
