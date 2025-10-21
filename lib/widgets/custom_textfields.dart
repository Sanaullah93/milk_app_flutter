import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milk_app/controllers/signup_Controller.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextEditingController controller;
  final bool isPassword;
  final bool? isPasswordHidden;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.icon,
    required this.validator,
    required this.controller,
    this.isPassword = false,
    this.isPasswordHidden,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final SignUpController controllerSignup = Get.put(SignUpController());
  bool isHidden = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.isPassword ? isHidden : false,
        validator: widget.validator,
        decoration: InputDecoration(
          prefixIcon: Icon(widget.icon, color: Colors.blueAccent),
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 12,
          ),
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    isHidden ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () => setState(() {
                    isHidden = !isHidden;
                  }),
                )
              : null,
        ),
      ),
    );
  }
}
