import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_registration_app/services/api_service.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController newPassController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();

  bool isNewPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isLoading = false;

Future<void> handleResetPassword() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => isLoading = true);

  try {
    final prefs = await SharedPreferences.getInstance();
    String? employeeId = prefs.getString("employeeId");

    if (employeeId == null) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session expired. Try again.")),
      );
      return;
    }

    final res = await APIService.resetPassword({
  "employeeId": employeeId,
  "newPassword": newPassController.text.trim(),
  "confirmPassword": confirmPassController.text.trim(),
});

    setState(() => isLoading = false);

    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server Error. Please try again.")),
      );
      return;
    }
    String message = "Something went wrong";

    if (res["message"] is String) {
      message = res["message"];
    } else if (res["message"] is Map) {
      message = res["message"]["msg"] ??
          res["message"]["message"] ??
          message;
    }

    bool success = res["success"] == true;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );

    if (success) {
      await prefs.remove("employeeId");
      await prefs.remove("loginToken");

      Navigator.popUntil(context, (route) => route.isFirst);
    }
  } catch (e) {
    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}


  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextEditingController? compareWith,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? obscureText : false,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Please enter $label";
          }

          if (label == "New Password") {
            if (value.length < 6) {
              return "Password must be at least 6 characters";
            }

            if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*?&]{6,}$')
                .hasMatch(value)) {
              return "Password must contain letter & number";
            }
          }

          if (label == "Confirm Password" && compareWith != null) {
            if (value != compareWith.text) {
              return "Passwords do not match";
            }
          }

          return null;
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade100,
          labelText: label,
          hintText: hintText,
          labelStyle: const TextStyle(color: Colors.orange),
          prefixIcon: Icon(icon, color: Colors.orange),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: Colors.orange,
                  ),
                  onPressed: onToggleVisibility,
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Colors.orange, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    newPassController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 35, bottom: 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFF8C00),
                  Color(0xFFFFB74D),
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  "Reset Password",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    buildTextField(
                      controller: newPassController,
                      label: "New Password",
                      hintText: "Enter new password",
                      icon: Icons.lock,
                      isPassword: true,
                      obscureText: !isNewPasswordVisible,
                      onToggleVisibility: () {
                        setState(() {
                          isNewPasswordVisible =
                              !isNewPasswordVisible;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    buildTextField(
                      controller: confirmPassController,
                      label: "Confirm Password",
                      hintText: "Re-enter new password",
                      icon: Icons.lock_outline,
                      isPassword: true,
                      obscureText: !isConfirmPasswordVisible,
                      compareWith: newPassController,
                      onToggleVisibility: () {
                        setState(() {
                          isConfirmPasswordVisible =
                              !isConfirmPasswordVisible;
                        });
                      },
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15),
                          ),
                        ),
                        onPressed:
                            isLoading ? null : handleResetPassword,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Reset Password",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}