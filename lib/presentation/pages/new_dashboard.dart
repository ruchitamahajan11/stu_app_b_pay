import 'package:flutter/material.dart';
import 'package:student_registration_app/presentation/pages/enquiry_page.dart';
import 'package:student_registration_app/presentation/pages/view_student_list_page.dart';
import '../../services/session_manager.dart';

class NewDashPage extends StatefulWidget {
  const NewDashPage({super.key});

  @override
  State<NewDashPage> createState() => _NewDashPageState();
}

class _NewDashPageState extends State<NewDashPage> {
  String employeeName = "";

  @override
  void initState() {
    super.initState();
    loadEmployeeName();
  }

  Future<void> loadEmployeeName() async {
    final name = await SessionManager.getEmployeeName();
    setState(() {
      employeeName = name ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFA726),
              Color(0xFFFF7043),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon:
                            const Icon(Icons.menu, color: Colors.white),
                        onPressed: () =>
                            Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.notifications,
                        color: Colors.white),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Welcome Card (UI SAME)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFFFF3E0)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Welcome Back,",
                        style: TextStyle(
                          fontSize: 24,
                          color: Color.fromARGB(136, 1, 1, 18),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        employeeName, // ✅ FIXED
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Have a productive day managing students.",
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // Action Section (UNCHANGED)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(
                            top: Radius.circular(30)),
                  ),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      _dashboardCard(
                          icon: Icons.person_add,
                          title: "New Enquiry",
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => StudentEnquiryPage(),
                              )
                            );
                          }),
                      _dashboardCard(
                          icon: Icons.app_registration,
                          title: "Registration",
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const StudentEnquiryPage())
                            );
                          }),
                      _dashboardCard(
                          icon: Icons.payments,
                          title: "Fees",
                          onTap: () {}),
                      _dashboardCard(
                          icon: Icons.people,
                          title: "Students",
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ViewStudentList(),
                              )
                            );
                          }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Drawer
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFA726),
              Color(0xFFFF7043),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              child: Center(
                child: Icon(
                  Icons.account_circle,
                  size: 80,
                  color: Colors.white,
                ),
              ),
            ),
            _drawerItem(Icons.dashboard, "Dashboard"),
            _drawerItem(Icons.person, "Profile"),
            _drawerItem(Icons.settings, "Settings"),
            _drawerItem(Icons.logout, "Logout"),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500),
      ),
      onTap: () {},
    );
  }

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFA726),
              Color(0xFFFF7043),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 42, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}