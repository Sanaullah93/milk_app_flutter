import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:milk_app/screens/admin_Dashboard.dart';
import 'package:milk_app/screens/admin_navigation.dart';
import 'package:milk_app/screens/supplier_dashboard.dart';
import 'package:milk_app/screens/supplier_navigation.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _animation = CurvedAnimation(parent: _controller!, curve: Curves.easeIn);
    _controller!.forward();

    Timer(const Duration(seconds: 5), checkUserStatus);
  }

  Future<void> checkUserStatus() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Get.off(() => const LoginScreen());
      return;
    }

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        Get.off(() => const LoginScreen());
        return;
      }

      final userData = userDoc.data() as Map<String, dynamic>?;

      if (userData == null || !userData.containsKey("role")) {
        Get.off(() => const LoginScreen());
        return;
      }

      String role = userData["role"];

      if (role.toLowerCase() == "admin") {
        Get.off(() => const AdminHomeScreen());
      } else if (role.toLowerCase() == "supplier") {
        Get.off(() => SupplierHomeScreen(supplierUid: user.uid));
      } else {
        Get.off(() => const LoginScreen());
      }
    } catch (e) {
      print("Error fetching user role: $e");
      Get.off(() => const LoginScreen());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0072B5), Color(0xFF00B4DB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _animation!,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircleAvatar(
                  radius: 45,

                  backgroundImage: const AssetImage("assets/icons.jpg"),
                ),
                SizedBox(height: 20),
                Text(
                  "Milk Ledger",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
