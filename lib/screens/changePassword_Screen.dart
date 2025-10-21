import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            showChangePasswordDialog(context);
          },
          child: const Text("Change Password"),
        ),
      ),
    );
  }

  void showChangePasswordDialog(BuildContext context) {
    final formChangePasswordKey = GlobalKey<FormState>();
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool isOldPasswordHidden = true;
    bool isNewPasswordHidden = true;
    bool isConfirmPasswordHidden = true;

    Future<void> changePassword() async {
      final user = FirebaseAuth.instance.currentUser;
      final cred = EmailAuthProvider.credential(
        email: user!.email!,
        password: oldPasswordController.text.trim(),
      );

      if (formChangePasswordKey.currentState!.validate()) {
        try {
          await user.reauthenticateWithCredential(cred);
          await user.updatePassword(newPasswordController.text.trim());

          Get.snackbar(
            "Success",
            "Password updated successfully!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          Navigator.pop(context); // Close dialog
        } on FirebaseAuthException catch (e) {
          Get.snackbar(
            "Error",
            e.message ?? "Password change failed",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Change Password"),
              content: SingleChildScrollView(
                child: Form(
                  key: formChangePasswordKey,
                  child: Column(
                    children: [
                      // Old Password
                      TextFormField(
                        controller: oldPasswordController,
                        obscureText: isOldPasswordHidden,
                        decoration: InputDecoration(
                          labelText: "Old Password",
                          suffixIcon: IconButton(
                            icon: Icon(
                              isOldPasswordHidden
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                isOldPasswordHidden = !isOldPasswordHidden;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter old password";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // New Password
                      TextFormField(
                        controller: newPasswordController,
                        obscureText: isNewPasswordHidden,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          suffixIcon: IconButton(
                            icon: Icon(
                              isNewPasswordHidden
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                isNewPasswordHidden = !isNewPasswordHidden;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter new password";
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // Confirm Password
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: isConfirmPasswordHidden,
                        decoration: InputDecoration(
                          labelText: "Confirm Password",
                          suffixIcon: IconButton(
                            icon: Icon(
                              isConfirmPasswordHidden
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                isConfirmPasswordHidden =
                                    !isConfirmPasswordHidden;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value != newPasswordController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                  ),
                  child: const Text("Update Password"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
