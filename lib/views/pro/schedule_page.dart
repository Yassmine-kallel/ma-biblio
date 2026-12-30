
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final List<String> availableTimes = [
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
  ];

  final Set<String> selectedTimes = {
    '09:00',
    '10:00',
    '11:00',
  };

  bool isLoading = false;
  bool isLoaded = false;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    loadSchedule();
  }

  Future<void> loadSchedule() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await firestore
          .collection('schedules')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final times = List<String>.from(doc.data()?['availableTimes'] ?? []);

        if (mounted) {
          setState(() {
            selectedTimes
              ..clear()
              ..addAll(times);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading schedule: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoaded = true);
      }
    }
  }

  Future<void> saveSchedule() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isLoading = true);

    try {
      await firestore.collection('schedules').doc(user.uid).set({
        'professionalId': user.uid,
        'availableTimes': selectedTimes.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Schedule saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Schedule'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: isLoaded
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Available Hours',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: availableTimes.map((time) {
                      final isSelected = selectedTimes.contains(time);

                      return FilterChip(
                        label: Text(time),
                        selected: isSelected,
                        selectedColor: Colors.deepPurple.shade100,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              selectedTimes.add(time);
                            } else {
                              selectedTimes.remove(time);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : saveSchedule,
                      child: isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Save Schedule'),
                    ),
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
