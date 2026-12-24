
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'views/auth/login_page.dart';

import 'views/client/home_client.dart';
import 'views/client/booking_page.dart';
import 'views/client/history_page.dart';

import 'views/pro/dashboard_pro.dart';
import 'views/pro/service_form_page.dart';
import 'views/pro/schedule_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ServiceBookingApp());
}

class ServiceBookingApp extends StatelessWidget {
  const ServiceBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Service Booking',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const MainNavigation();
        }

        return const LoginPage();
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  bool isProfessional = false;

  @override
  Widget build(BuildContext context) {
    final clientPages = [
      const HomeClient(),
      const BookingPage(),
      const HistoryPage(),
    ];

    final professionalPages = [
      const DashboardPro(),
      const ServiceFormPage(),
      const SchedulePage(),
    ];

    final pages = isProfessional ? professionalPages : clientPages;

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () {
              setState(() {
                isProfessional = !isProfessional;
                selectedIndex = 0;
              });
            },
            child: Text(
              isProfessional
                  ? 'Switch to Client'
                  : 'Switch to Professional',
            ),
          ),
          NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            destinations: isProfessional
                ? const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard),
                      label: 'Dashboard',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.add_business),
                      label: 'Services',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.schedule),
                      label: 'Schedule',
                    ),
                  ]
                : const [
                    NavigationDestination(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calendar_month),
                      label: 'Booking',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history),
                      label: 'History',
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}
