import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milk_app/screens/admin_navigation.dart';
import 'package:milk_app/screens/supplier_navigation.dart';
import 'package:milk_app/screens/login_Screen.dart';

class LoginController extends GetxController {
  // 🔹 Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // 🔹 Form Key
  final formLoginKey = GlobalKey<FormState>();

  // 🔹 State
  RxBool isPasswordHidden = true.obs;

  /// 🔹 LOGIN FUNCTION
  Future<void> login() async {
    if (!formLoginKey.currentState!.validate()) return;

    try {
      // ✅ Firebase Auth Login
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      String uid = userCredential.user!.uid;

      // ✅ Fetch User Role from Firestore
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!snapshot.exists) {
        Get.snackbar(
          "Error",
          "User record not found in database.",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange.withOpacity(0.7),
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
        );
        return;
      }

      Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
      String role = data['role'] ?? "User";

      // ✅ Success Snackbar
      Get.snackbar(
        "Welcome Back!",
        "Logged in as $role",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.7),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );

      // ✅ Navigate based on role
      if (role == "Admin") {
        Get.offAll(() => const AdminHomeScreen());
      } else if (role == "Supplier") {
        Get.offAll(() => SupplierHomeScreen(supplierUid: uid));
      } else {
        Get.snackbar(
          "Access Denied",
          "Unknown user role: $role",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent.withOpacity(0.7),
          colorText: Colors.white,
        );
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        "Login Failed",
        e.message ?? "Something went wrong",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent.withOpacity(0.7),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  /// 🔹 Dispose Controllers
  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
