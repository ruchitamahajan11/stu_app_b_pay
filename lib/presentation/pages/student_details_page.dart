import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:student_registration_app/presentation/pages/edit_fees_page.dart';
import '../../services/api_service.dart';

class StudentDetailsPage extends StatefulWidget {
  final String registrationNo;

  const StudentDetailsPage({
    super.key,
    required this.registrationNo,
  });

  @override
  State<StudentDetailsPage> createState() => _StudentDetailsPageState();
}

class _StudentDetailsPageState extends State<StudentDetailsPage> {
  Map<String, dynamic>? student;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchStudent();
  }

  Future<void> fetchStudent() async {
    setState(() => loading = true);

    final response =
        await APIService.getStudentByRegistrationNo(widget.registrationNo);

    if (response != null && response["success"] == true) {
      setState(() {
        student = response["data"];
        loading = false;
      });
    } else {
      setState(() => loading = false);
    }
  }

  String formatDate(String? isoDate) {
    if (isoDate == null) return "-";
    final date = DateTime.parse(isoDate);
    return DateFormat("dd MMM yyyy").format(date);
  }

  Widget buildInfoTile(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.orange.shade100,
            child: Icon(icon, color: Colors.orange),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 15),
            ),
          )
        ],
      ),
    );
  }

  Widget buildCard(String title, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 255, 98, 0).withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 255, 136, 0),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.orange),
        ),
      );
    }

    if (student == null) {
      return const Scaffold(
        body: Center(child: Text("Student not found")),
      );
    }

    final name =
        "${student!["fname"] ?? ""} ${student!["lname"] ?? ""}".trim();

    final branch = student!["requiredLocation"];
    final course = student!["courseId"];
    final courseName = course != null ? course["name"] ?? "-" : "-";
    final fees = course != null ? "${course["feesAmount"] ?? "-"}" : "-";
    final duration = course != null ? course["duration"] ?? "-" : "-";

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 227, 181, 135),
      body: SingleChildScrollView(
        child: Column(
          children: [

            /// 🔥 Gradient Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 255, 60, 0),
                    Color.fromARGB(235, 255, 158, 62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [

                  //Profile Photo
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    backgroundImage: student!["photo"] != null
                        ? NetworkImage(student!["photo"])
                        : null,
                    child: student!["photo"] == null
                        ? Text(
                            name.isNotEmpty
                                ? name[0].toUpperCase()
                                : "S",
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          )
                        : null,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  Text(
                    student!["registration_no"] ?? "",
                    style: const TextStyle(color: Colors.white70,fontWeight: FontWeight.bold,),
                  ),

                  Text(
                    "Branch : $branch",
                    style: const TextStyle(color: Colors.white70,fontWeight: FontWeight.bold,),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  //Personal Info
                  buildCard(
                    "Personal Information",
                    Column(
                      children: [
                        buildInfoTile(Icons.phone,
                            student!["contact"] ?? ""),
                        buildInfoTile(Icons.email,
                            student!["email"] ?? ""),
                        buildInfoTile(Icons.location_on,
                            student!["address"] ?? ""),
                        buildInfoTile(Icons.school,
                            student!["qualification"] ?? ""),
                        buildInfoTile(Icons.work,
                            student!["requiredLocation"] ?? ""),
                        buildInfoTile(Icons.cake,
                            formatDate(student!["DOB"])),
                        buildInfoTile(Icons.person,
                            student!["gender"] ?? ""),
                        buildInfoTile(Icons.percent,
                            "${student!["gradePercentage"] ?? "-"}%"),
                      ],
                    ),
                  ),

                  //Parent Info
                  buildCard(
                    "Parent Information",
                    Column(
                      children: [
                        buildInfoTile(Icons.person,
                            student!["parentName"] ?? ""),
                        buildInfoTile(Icons.phone,
                            student!["parentContact"] ?? ""),
                        buildInfoTile(Icons.work,
                            student!["parentOccupation"] ?? ""),
                      ],
                    ),
                  ),

                  //Info
                  buildCard(
                    "Course Details",
                    Column(
                      children: [
                        buildInfoTile(Icons.menu_book, courseName),
                        buildInfoTile(Icons.currency_rupee, fees),
                        buildInfoTile(Icons.schedule, duration),
                        const SizedBox(height: 10,),
                        ElevatedButton(
                        onPressed: (){
                          Navigator.push(context, 
                          MaterialPageRoute(
                            builder: (_) => const EditFeesPage()));
                        }, 
                        child: Row(children: [
                          Icon(Icons.edit),
                          Text ("Edit Fee Installements"),
                        ]),                         
                        )
                      ],
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}