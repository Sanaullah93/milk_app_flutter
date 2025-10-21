import 'package:flutter/material.dart';
import 'package:milk_app/screens/profile_Screen.dart';
import 'package:milk_app/screens/supplier_dashboard.dart';
import 'package:milk_app/screens/supplier_milk_history_Screen.dart';
import 'package:milk_app/screens/supplier_payment_Screen.dart';

class SupplierHomeScreen extends StatefulWidget {
  final String supplierUid; // Logged-in supplier UID

  const SupplierHomeScreen({super.key, required this.supplierUid});

  @override
  State<SupplierHomeScreen> createState() => _SupplierHomeScreenState();
}

class _SupplierHomeScreenState extends State<SupplierHomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      SupplierDashboardScreen(supplierUid: widget.supplierUid), // UID pass karo
      SupplierMilkHistoryScreen(supplierUid: widget.supplierUid),
      SupplierPaymentScreen(supplierUid: widget.supplierUid),

      const MilkProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
          BottomNavigationBarItem(
            icon: Icon(Icons.payments),
            label: "Payments",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
