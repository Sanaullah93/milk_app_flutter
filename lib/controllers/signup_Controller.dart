import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:milk_app/models/user_model.dart';
import 'package:milk_app/screens/admin_navigation.dart';
import 'package:milk_app/screens/supplier_navigation.dart';

class SignUpController extends GetxController {
  // 🔹 Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // 🔹 Form Key
  final formSignupKey = GlobalKey<FormState>();

  // 🔹 State
  RxBool isPasswordHidden = true.obs;
  RxBool isConfirmPasswordHidden = true.obs;
  RxString selectedRole = "Supplier".obs;

  /// 🔹 SIGN UP FUNCTION
  Future<void> signUp() async {
    if (!formSignupKey.currentState!.validate()) return;

    try {
      // ✅ Firebase Auth — Create User
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      // ✅ Get UID of created user
      String uid = userCredential.user!.uid;

      // ✅ Create User Model
      UserModel userModel = UserModel(
        uid: uid,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        role: selectedRole.value,
      );

      // ✅ Save to Firestore
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set(userModel.toMap());

      // ✅ Success Message
      Get.snackbar(
        "Success",
        "Account Created Successfully!",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.7),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );

      // ✅ Navigate based on role
      if (selectedRole.value == "Supplier") {
        Get.offAll(() => SupplierHomeScreen(supplierUid: uid));
      } else {
        Get.offAll(() => AdminHomeScreen());
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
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
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
