import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_registration_app/services/api_service.dart';
import 'otp_verification_page.dart';

class ForgotPass extends StatefulWidget {
  const ForgotPass({super.key});

  @override
  State<ForgotPass> createState() => _ForgotPassState();
}

class _ForgotPassState extends State<ForgotPass> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();

  Future<void> sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    String input = emailController.text.trim();
    Map<String, dynamic> body = {};

    // Detect email or mobile
    if (RegExp(r'^[0-9]{10}$').hasMatch(input)) {
      body = {"mobileNo": input};
    } else {
      body = {"email": input};
    }

    final res = await APIService.requestOTP(body);

    if (res != null && res["success"] == true) {
      String empId = res["data"]["employeeId"];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("employeeId", empId);
      await prefs.setString("loginToken", input);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res["message"])),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const OTPVerificationPage(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res?["message"] ?? "Failed to send OTP"),
        ),
      );
    }
  }

  // ================= TEXT FIELD =================
  Widget buildTextField() {
    return TextFormField(
      controller: emailController,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter email or mobile";
        }

        if (!RegExp(r'^([\w\.\-]+)@([\w\-]+)((\.(\w){2,3})+)$')
                .hasMatch(value) &&
            !RegExp(r'^[0-9]{10}$').hasMatch(value)) {
          return "Enter valid email or mobile";
        }

        return null;
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade100,
        labelText: "Enter email or phone number",
        labelStyle: const TextStyle(color: Colors.orange),
        prefixIcon: const Icon(Icons.email, color: Colors.orange),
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
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  // ================= UI =================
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
                  "Forgot Password",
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
                    buildTextField(),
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
                        onPressed: sendCode,
                        child: const Text(
                          "Send Code",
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