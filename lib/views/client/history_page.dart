import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: Colors.deepPurple,
              ),
              title: const Text('Haircut'),
              subtitle: const Text('Date: 25/12/2026\nTime: 10:00'),
              trailing: const Text(
                'Pending',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.spa,
                color: Colors.deepPurple,
              ),
              title: const Text('Beauty Service'),
              subtitle: const Text('Date: 20/12/2026\nTime: 14:00'),
              trailing: const Text(
                'Confirmed',
                style: TextStyle(color: Colors.green),
              ),
            ),
          ),
        ],
      ),
    );
  }
}