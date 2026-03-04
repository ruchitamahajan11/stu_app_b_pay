//fees detail

import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'view_student_list_page.dart';
import 'package:student_registration_app/services/api_service.dart';
/// ================= STATIC PAYMENT STORE =================
class StaticPaymentStore {
  static final Map<String, Map<String, dynamic>> payments = {};
}

/// ================= PAYMENT RECEIPT PAGE =================
class PaymentReceiptPage extends StatelessWidget {
  final String studentId;
  final Map<String, dynamic> paymentData;

  const PaymentReceiptPage({
    super.key,
    required this.studentId,
    required this.paymentData,
  });

  Future<Uint8List> generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(25),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("Payment Receipt",
                    style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Text("Receipt No: ${paymentData["receiptNumber"]}"),
                pw.Text("Transaction ID: ${paymentData["transactionId"]}"),
                pw.Text("Student ID: ${paymentData["studentId"]}"),
                pw.SizedBox(height: 15),
                pw.Text("Mode of Payment: ${paymentData["modeOfPayment"]}"),
                pw.Text("Installment No: ${paymentData["installmentNo"]}"),
                pw.SizedBox(height: 15),
                pw.Text("Total Fees: ${paymentData["totalFees"]}"),
                pw.Text("Discount %: ${paymentData["discountPercent"]}"),
                pw.Text("Final Price: ${paymentData["finalPrice"]}"),
                pw.SizedBox(height: 15),
                pw.Text("Paid Amount: ${paymentData["paidAmount"]}"),
                pw.Text("Remaining Amount: ${paymentData["remainingAmount"]}"),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment Receipt"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Receipt No: ${paymentData["receiptNumber"]}"),
            Text("Transaction ID: ${paymentData["transactionId"]}"),
            Text("Total Fees: ${paymentData["totalFees"]}"),
            Text("Discount %: ${paymentData["discountPercent"]}"),
            Text("Final Price: ${paymentData["finalPrice"]}"),
            Text("Installment: ${paymentData["installmentNo"]}"),
            Text("Paid: ${paymentData["paidAmount"]}"),
            Text("Remaining: ${paymentData["remainingAmount"]}"),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final pdfData = await generatePdf();
                await Printing.layoutPdf(
                  onLayout: (format) async => pdfData,
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange),
              child: const Text("Generate PDF",
                  style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ViewStudentList()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange),
              child: const Text("Go To Dashboard",
                  style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}

/// ================= FEES DETAILS PAGE =================
class FeesDetailsPage extends StatefulWidget {
  final String studentId;
  final String registrationNo;

  const FeesDetailsPage({
    super.key,
    required this.studentId,
    required this.registrationNo,
  });

  @override
  State<FeesDetailsPage> createState() => _FeesDetailsPageState();
}

class _FeesDetailsPageState extends State<FeesDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final totalAmountController = TextEditingController();
  final discountController = TextEditingController();
  final finalPriceController = TextEditingController();
  final installmentController = TextEditingController();
  final paidAmountController = TextEditingController();
  final remainingAmountController = TextEditingController();

  late DateTime currentDate;
  late DateTime nextInstallmentDate;

  String transactionId = "";
  String receiptNumber = "";

  List<String> paymentModes = [];
  String? selectedPaymentMode;
  bool isLoadingModes = true;

  @override
  void initState() {
    super.initState();

    currentDate = DateTime.now();
    nextInstallmentDate =
        DateTime(currentDate.year, currentDate.month + 1, currentDate.day);

    transactionId =
        "TXN${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}";

    receiptNumber =
        "RCPT${DateFormat("yyyyMMdd").format(DateTime.now())}-${Random().nextInt(999)}";

    fetchPaymentModes(); 
  }

  Future<void> fetchPaymentModes() async {
    final modes = await APIService.getPaymentModes();

    setState(() {
      paymentModes = modes;
      selectedPaymentMode =
          modes.isNotEmpty ? modes.first : null;
      isLoadingModes = false;
    });
  }

  void calculateFinalPrice() {
    double total = double.tryParse(totalAmountController.text) ?? 0;
    double discountPercent = double.tryParse(discountController.text) ?? 0;

    double finalPrice = total - (total * discountPercent / 100);

    finalPriceController.text = finalPrice.toStringAsFixed(2);

    calculateInstallmentAmount();
  }

  void calculateInstallmentAmount() {
    double finalPrice = double.tryParse(finalPriceController.text) ?? 0;
    int installments = int.tryParse(installmentController.text) ?? 0;

    if (installments > 0) {
      double perInstallment = finalPrice / installments;
      paidAmountController.text = perInstallment.toStringAsFixed(2);
      remainingAmountController.text =
          (finalPrice - perInstallment).toStringAsFixed(2);
    }
  }

  void calculateRemaining() {
    double finalPrice = double.tryParse(finalPriceController.text) ?? 0;
    double paid = double.tryParse(paidAmountController.text) ?? 0;

    remainingAmountController.text =
        (finalPrice - paid).toStringAsFixed(2);
  }

  Future<void> submitFees() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedPaymentMode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Payment Mode")),
      );
      return;
    }

    final paymentMap = {
      "studentId": widget.studentId,
      "receiptNumber": receiptNumber,
      "transactionId": transactionId,
      "modeOfPayment": selectedPaymentMode, // ✅ DYNAMIC
      "totalFees": totalAmountController.text,
      "discountPercent": discountController.text,
      "finalPrice": finalPriceController.text,
      "installmentNo": installmentController.text,
      "paidAmount": paidAmountController.text,
      "remainingAmount": remainingAmountController.text,
      "currentDate": DateFormat("dd-MM-yyyy").format(currentDate),
      "nextInstallmentDate":
          DateFormat("dd-MM-yyyy").format(nextInstallmentDate),
    };

    StaticPaymentStore.payments[widget.studentId] = paymentMap;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentReceiptPage(
          studentId: widget.studentId,
          paymentData: paymentMap,
        ),
      ),
    );
  }

  Widget field(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text,
      Function(String)? onChanged,
      bool readOnly = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: type,
        onChanged: onChanged,
        validator: (v) =>
            v == null || v.isEmpty ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget paymentModeDropdown() {
    if (isLoadingModes) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 15),
        child: CircularProgressIndicator(),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: selectedPaymentMode,
        items: paymentModes
            .map((mode) => DropdownMenuItem(
                  value: mode,
                  child: Text(mode),
                ))
            .toList(),
        onChanged: (value) {
          setState(() {
            selectedPaymentMode = value;
          });
        },
        validator: (value) =>
            value == null ? "Select Payment Mode" : null,
        decoration: InputDecoration(
          labelText: "Mode of Payment",
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fees Entry"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                field("Total Fees", totalAmountController,
                    type: TextInputType.number,
                    onChanged: (_) => calculateFinalPrice()),
                field("Discount %", discountController,
                    type: TextInputType.number,
                    onChanged: (_) => calculateFinalPrice()),
                field("Final Price", finalPriceController,
                    type: TextInputType.number,
                    readOnly: true),

                paymentModeDropdown(), 

                field("Installment", installmentController,
                    type: TextInputType.number,
                    onChanged: (_) => calculateInstallmentAmount()),
                field("Paid Amount", paidAmountController,
                    type: TextInputType.number,
                    onChanged: (_) => calculateRemaining()),
                field("Remaining", remainingAmountController,
                    type: TextInputType.number,
                    readOnly: true),

                const SizedBox(height: 10),

                Text(
                  "Current Date: ${DateFormat("dd-MM-yyyy").format(currentDate)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "Next Installment Date: ${DateFormat("dd-MM-yyyy").format(nextInstallmentDate)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: submitFees,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange),
                  child: const Text("SAVE",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}