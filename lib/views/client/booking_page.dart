
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/service.dart';
import '../../services/service_service.dart';
import '../../services/booking_service.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final ServiceService serviceService = ServiceService();
  final BookingService bookingService = BookingService();

  Service? selectedService;
  DateTime? selectedDate;
  String? selectedTime;

  List<String> availableTimes = [];

  bool isLoadingSchedule = false;
  bool isBooking = false;

  Future<void> loadAvailableTimes(String professionalId) async {
    setState(() {
      isLoadingSchedule = true;
      availableTimes = [];
      selectedTime = null;
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('schedules')
          .doc(professionalId)
          .get();

      if (doc.exists) {
        final times = List<String>.from(
          doc.data()?['availableTimes'] ?? [],
        );

        if (mounted) {
          setState(() {
            availableTimes = times;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading times: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingSchedule = false;
        });
      }
    }
  }

  Future<void> confirmBooking() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null ||
        selectedService == null ||
        selectedDate == null ||
        selectedTime == null) {
      return;
    }

    setState(() {
      isBooking = true;
    });

    try {
      await bookingService.createBooking(
        clientId: user.uid,
        professionalId: selectedService!.professionalId,
        serviceId: selectedService!.id,
        date: selectedDate!,
        time: selectedTime!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking created successfully!'),
        ),
      );

      setState(() {
        selectedService = null;
        selectedDate = null;
        selectedTime = null;
        availableTimes = [];
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Service'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Service>>(
        stream: serviceService.getAllServices(),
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

          final services = snapshot.data ?? [];

          if (services.isEmpty) {
            return const Center(
              child: Text('No services available yet.'),
            );
          }

          final selectedServiceExists = selectedService != null &&
              services.any(
                (service) => service.id == selectedService!.id,
              );

          final selectedServiceId =
              selectedServiceExists ? selectedService!.id : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose a Service',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  initialValue: selectedServiceId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Available Services',
                  ),
                  items: services.map((service) {
                    return DropdownMenuItem<String>(
                      value: service.id,
                      child: Text(
                        '${service.name} - ${service.price} DT',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: isBooking
                      ? null
                      : (serviceId) {
                          if (serviceId == null) return;

                          final service = services.firstWhere(
                            (s) => s.id == serviceId,
                          );

                          setState(() {
                            selectedService = service;
                            selectedDate = null;
                            selectedTime = null;
                          });

                          loadAvailableTimes(service.professionalId);
                        },
                ),

                const SizedBox(height: 25),

                const Text(
                  'Reservation Calendar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CalendarDatePicker(
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(
                        const Duration(days: 365),
                      ),
                      onDateChanged: (date) {
                        if (selectedService == null || isBooking) {
                          return;
                        }

                        setState(() {
                          selectedDate = date;
                          selectedTime = null;
                        });
                      },
                    ),
                  ),
                ),

                if (selectedDate != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Selected date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                const Text(
                  'Choose an Available Time',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                if (selectedService == null)
                  const Text('Please choose a service first.')
                else if (isLoadingSchedule)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (availableTimes.isEmpty)
                  const Text(
                    'No available times for this professional.',
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: availableTimes.map((time) {
                      return ChoiceChip(
                        label: Text(time),
                        selected: selectedTime == time,
                        selectedColor: Colors.deepPurple.shade100,
                        onSelected: isBooking
                            ? null
                            : (selected) {
                                setState(() {
                                  selectedTime =
                                      selected ? time : null;
                                });
                              },
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedService != null &&
                            selectedDate != null &&
                            selectedTime != null &&
                            !isBooking
                        ? confirmBooking
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                    child: isBooking
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('Confirm Booking'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
