import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/enquiry_page.dart';
import 'package:student_registration_app/presentation/widgets/appbar.dart';
import '../../services/api_service.dart';
import 'student_details_page.dart';

class ViewStudentList extends StatefulWidget {
  ViewStudentList({super.key});

  @override
  State<ViewStudentList> createState() => _ViewStudentList();
}

class _ViewStudentList extends State<ViewStudentList> {
  List<Map<String, dynamic>> students = [];
  bool loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    setState(() => loading = true);

    final registrations = await APIService.getRegistrations();
    final enquiries = await APIService.getEnquiries();

    /// Merge enquiry into registration using eid or courseId
    for (var reg in registrations) {
      final enquiry = enquiries.firstWhere(
        (e) => e["eid"] == reg["eid"] || e["courseName"] == reg["courseId"],
        orElse: () => {},
      );
      reg["enquiry"] = enquiry;
    }

    setState(() {
      students = registrations;
      loading = false;
    });
  }

  /// ✅ UPDATED SEARCH FUNCTION
  Future<void> searchStudent() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => loading = true);

    /// 1️⃣ Search by Registration Number
    final regResult =
        await APIService.getStudentByRegistrationNo(query);

    if (regResult != null) {
      Map<String, dynamic> studentData =
          regResult.containsKey("data")
              ? regResult["data"]
              : regResult;

      setState(() {
        students = [studentData];
        loading = false;
      });
      return;
    }

    /// 2️⃣ Search by Contact Number
    final contactResult =
        await APIService.getStudentByContact(query);

    if (contactResult != null) {
      Map<String, dynamic> studentData =
          contactResult.containsKey("data")
              ? contactResult["data"]
              : contactResult;

      setState(() {
        students = [studentData];
        loading = false;
      });
      return;
    }

    /// 3️⃣ Search by Name
    final nameResults =
        await APIService.searchStudentByName(query);

    if (nameResults.isNotEmpty) {
      setState(() {
        students =
            List<Map<String, dynamic>>.from(nameResults);
        loading = false;
      });
      return;
    }

    /// ❌ Not Found
    setState(() {
      students = [];
      loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Student not found")),
    );
  }

  void clearSearch() {
    _searchController.clear();
    loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context, title: "Dashboard"),
      body: Column(
        children: [
          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText:
                          "Search by Reg No / Contact / Name",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon:
                                      const Icon(Icons.clear),
                                  onPressed: clearSearch,
                                )
                              : null,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                    onSubmitted: (_) => searchStudent(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: searchStudent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding:
                        const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16),
                  ),
                  child: const Text("Search"),
                ),
              ],
            ),
          ),

          /// STUDENT LIST
          Expanded(
            child: loading
                ? const Center(
                    child:
                        CircularProgressIndicator())
                : students.isEmpty
                    ? const Center(
                        child:
                            Text("No students found"))
                    : ListView.builder(
                        padding:
                            const EdgeInsets.all(16),
                        itemCount:
                            students.length,
                        itemBuilder:
                            (context, index) {
                          final student =
                              students[index];
                          final name =
                              "${student["fname"] ?? ""} ${student["lname"] ?? ""}";

                          return Card(
                            elevation: 4,
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(15),
                              side:
                                  const BorderSide(
                                color:
                                    Colors.orange,
                                width: 1.5,
                              ),
                            ),
                            margin:
                                const EdgeInsets
                                    .only(
                                        bottom: 16),
                            child: Padding(
                              padding:
                                  const EdgeInsets
                                      .all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  Text(
                                    "Reg No: ${student["registration_no"] ?? ""}",
                                    style:
                                        const TextStyle(
                                      fontSize:
                                          16,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),
                                  const SizedBox(
                                      height: 8),
                                  Text(name,
                                      style:
                                          const TextStyle(
                                              fontSize:
                                                  16)),
                                  const SizedBox(
                                      height: 12),
                                  Align(
                                    alignment:
                                        Alignment
                                            .centerRight,
                                    child:
                                        ElevatedButton(
                                      style:
                                          ElevatedButton
                                              .styleFrom(
                                        backgroundColor:
                                            Colors
                                                .orange,
                                      ),
                                      onPressed:
                                          () {
                                        Navigator
                                            .push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (_) =>
                                                    StudentDetailsPage(
                                              registrationNo:
                                                  student["registration_no"],
                                            ),
                                          ),
                                        );
                                      },
                                      child:
                                          const Text(
                                        "View Details",
                                        style:
                                            TextStyle(
                                                color:
                                                    Colors.black),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}