import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_registration_app/presentation/pages/auth/reset_password.dart';
import 'package:student_registration_app/services/api_service.dart';

class OTPVerificationPage extends StatefulWidget {
  const OTPVerificationPage({super.key});

  @override
  State<OTPVerificationPage> createState() =>
      _OTPVerificationPageState();
}

class _OTPVerificationPageState
    extends State<OTPVerificationPage> {

  final List<TextEditingController> controllers =
      List.generate(6, (_) => TextEditingController());

  String? employeeId;
  String? loginToken;

  int secondsRemaining = 150;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadUserData();
    startTimer();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    employeeId = prefs.getString("employeeId");
    loginToken = prefs.getString("loginToken");
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining == 0) {
        timer?.cancel();
      } else {
        setState(() => secondsRemaining--);
      }
    });
  }

  String get timeText {
    int m = secondsRemaining ~/ 60;
    int s = secondsRemaining % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  String getEnteredOtp() {
    return controllers.map((c) => c.text).join();
  }

  // ================= VERIFY OTP =================
  Future<void> verifyOtp() async {
    String otp = getEnteredOtp();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter 6 digit OTP")),
      );
      return;
    }

    final res = await APIService.verifyOTP({
      "employeeId": employeeId,
      "otp": otp,
    });

    if (res != null && res["success"] == true) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Success"),
          content: Text(res["message"]),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (_)=> const ResetPassword(),));
              },
              child: const Text("reset password"),
            )
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(res?["message"] ?? "Invalid OTP")),
      );
    }
  }
  //resend otp
  Future<void> resendOtp() async {
    if (loginToken == null) return;

    Map<String, dynamic> body = {};

    if (RegExp(r'^[0-9]{10}$').hasMatch(loginToken!)) {
      body = {"mobileNo": loginToken};
    } else {
      body = {"email": loginToken};
    }

    final res = await APIService.requestOTP(body);

    if (res != null && res["success"] == true) {
      setState(() => secondsRemaining = 150);
      startTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res["message"])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                res?["message"] ?? "Failed to resend OTP")),
      );
    }
  }

  Widget otpBox(int index) {
    return SizedBox(
      width: 45,
      child: TextField(
        controller: controllers[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration:
            const InputDecoration(counterText: ""),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).nextFocus();
          }
          if (value.isEmpty && index > 0) {
            FocusScope.of(context).previousFocus();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    for (var c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF6A00);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: orange.withOpacity(.1),
                  ),
                  child: const Icon(Icons.lock_clock,
                      size: 50, color: orange),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Verify OTP",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Enter the 6-digit code sent to your mobile",
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, otpBox),
                ),

                const SizedBox(height: 25),

                Text(
                  "Resend in $timeText",
                  style: const TextStyle(
                      fontWeight: FontWeight.w600),
                ),

                TextButton(
                  onPressed:
                      secondsRemaining == 0
                          ? resendOtp
                          : null,
                  child: const Text("Resend OTP"),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                    child:
                        const Text("VERIFY OTP"),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}