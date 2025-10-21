import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:milk_app/screens/login_Screen.dart';
import 'package:milk_app/screens/updateProfile_Screen.dart';

class MilkProfileScreen extends StatefulWidget {
  const MilkProfileScreen({super.key});

  @override
  State<MilkProfileScreen> createState() => _MilkProfileScreenState();
}

class _MilkProfileScreenState extends State<MilkProfileScreen> {
  User? user = FirebaseAuth.instance.currentUser;
  final Color primaryColor = Colors.deepPurple;

  String name = "";
  String email = "";
  String role = "";
  String phone = "";
  String avatarUrl = "";

  final List<String> avatarOptions = [
    "assets/avatar1.jpg",
    "assets/avatar2.jpg",
    "assets/avatar6.jpg",
    "assets/avatar8.jpg",
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      if (snapshot.exists) {
        var data = snapshot.data()!;
        if (!mounted) return;
        setState(() {
          name = data["name"] ?? "";
          email = data["email"] ?? "";
          role = data["role"] ?? "User";
          phone = data["phone"] ?? "";
          avatarUrl = data["avatarUrl"] ?? avatarOptions[0];
        });
      }
    }
  }

  Future<void> _updateAvatar(String url) async {
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .update({"avatarUrl": url});
      setState(() => avatarUrl = url);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAll(() => const LoginScreen());
  }

  Future<void> _changePassword(String oldPassword, String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    final cred = EmailAuthProvider.credential(
      email: user!.email!,
      password: oldPassword,
    );

    try {
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      Get.snackbar(
        "Success",
        "Password updated successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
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

  void _showChangePasswordDialog() {
    final formProfileKey = GlobalKey<FormState>();
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool isOldPasswordHidden = true;
    bool isNewPasswordHidden = true;
    bool isConfirmPasswordHidden = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                "Change Password",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formProfileKey,
                  child: Column(
                    children: [
                      _buildPasswordField(
                        "Old Password",
                        oldPasswordController,
                        isOldPasswordHidden,
                        () {
                          setState(() {
                            isOldPasswordHidden = !isOldPasswordHidden;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildPasswordField(
                        "New Password",
                        newPasswordController,
                        isNewPasswordHidden,
                        () {
                          setState(() {
                            isNewPasswordHidden = !isNewPasswordHidden;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildPasswordField(
                        "Confirm Password",
                        confirmPasswordController,
                        isConfirmPasswordHidden,
                        () {
                          setState(() {
                            isConfirmPasswordHidden = !isConfirmPasswordHidden;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text("Cancel"),
                  onPressed: () => Navigator.pop(context),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                  ),
                  child: const Text(
                    "Update",
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () {
                    if (formProfileKey.currentState!.validate()) {
                      _changePassword(
                        oldPasswordController.text.trim(),
                        newPasswordController.text.trim(),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool hidden,
    VoidCallback toggleVisibility,
  ) {
    return TextFormField(
      controller: controller,
      obscureText: hidden,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: toggleVisibility,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Enter $label";
        }
        if (label == "New Password" && value.length < 6) {
          return "Password must be at least 6 characters";
        }
        return null;
      },
    );
  }

  void _showAvatarSelection() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Select Avatar",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                ),
                itemCount: avatarOptions.length,
                itemBuilder: (context, index) {
                  String avatar = avatarOptions[index];
                  bool isSelected = avatar == avatarUrl;
                  return GestureDetector(
                    onTap: () {
                      _updateAvatar(avatar);
                      Navigator.pop(context);
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          backgroundImage: AssetImage(avatar),
                          radius: 30,
                        ),
                        if (isSelected)
                          const Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.green,
                              child: Icon(
                                Icons.check,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openUpdateProfileScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateProfileScreen(
          name: name,
          email: email,
          role: role,
          phone: phone,
        ),
      ),
    ).then((_) => _loadUserData());
  }

  Widget _buildInfoTile(
    String title,
    String value,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(icon, color: primaryColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(value.isEmpty ? "Not Provided" : value),
        trailing: onTap != null
            ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
            : null,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildAvatarSection(),
            const SizedBox(height: 10),
            Text(
              name.isEmpty ? "Your Name" : name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                role,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoTile("Email", email, Icons.email, null),
            _buildInfoTile("Phone", phone, Icons.phone, null),
            _buildInfoTile(
              "Update Profile",
              "Tap to edit",
              Icons.edit,
              _openUpdateProfileScreen,
            ),
            _buildInfoTile(
              "Change Password",
              "••••••••",
              Icons.lock,
              _showChangePasswordDialog,
            ),
            _buildInfoTile("Logout", "Logout account", Icons.logout, _logout),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: primaryColor.withOpacity(0.2),
          backgroundImage: avatarUrl.startsWith("assets/")
              ? AssetImage(avatarUrl) as ImageProvider
              : NetworkImage(avatarUrl),
        ),
        Positioned(
          child: GestureDetector(
            onTap: _showAvatarSelection,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: primaryColor,
              child: const Icon(Icons.edit, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }
}
