import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/services/auth_service.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:eventsapp/welcome/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Registerss extends StatefulWidget {
  const Registerss({super.key});

  @override
  State<Registerss> createState() => _RegisterssState();
}

class _RegisterssState extends State<Registerss> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rollNoController = TextEditingController();

  String? selectedDepartment;
  String? selectedCourse;
  String? selectedSemester;
  String? selectedRole;

  bool _obscurePassword = true;
  bool _loading = false;

  final List<String> departments = ["IT", "Commerce", "Management"];
  final List<String> courses = ["BCA", "BSc", "BCom", "BBA"];
  final List<String> semesters = ["Sem 1", "Sem 2", "Sem 3", "Sem 4", "Sem 5", "Sem 6"];
  final List<String> roles = ["Student", "Sub Admin"];

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> _registerUser() async {
    bool isStudent = selectedRole == "Student";
    
    // Basic validation for all roles
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty || selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all basic fields")));
      return;
    }

    // Extra validation ONLY for Students
    if (isStudent && (_rollNoController.text.isEmpty || selectedDepartment == null || selectedCourse == null || selectedSemester == null)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill academic details")));
      return;
    }

    setState(() => _loading = true);

    try {
      UserCredential? userCredential = await _authService.registerUser(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (userCredential != null) {
        String role = isStudent ? "user" : "sub_admin";
        bool isApproved = isStudent; // Student is auto-approved, Sub Admin needs approval

        await _firestoreService.addUser({
          "name": _nameController.text.trim(),
          "email": _emailController.text.trim(),
          "rollNo": isStudent ? _rollNoController.text.trim() : "N/A",
          "department": isStudent ? selectedDepartment : "N/A",
          "course": isStudent ? selectedCourse : "N/A",
          "semester": isStudent ? selectedSemester : "N/A",
          "uid": userCredential.user!.uid,
          "createdAt": Timestamp.now(),
          "role": role,
          "approved": isApproved,
        }, userCredential.user!.uid);

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registration Successful 🎉")));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const Login()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isStudent = selectedRole == "Student";

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff4e73df), Color(0xff1cc88a)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: Column(
                children: [
                  const Text("Create Account", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xff4e73df))),
                  const SizedBox(height: 25),
                  TextField(controller: _nameController, decoration: _inputDecoration("Full Name", Icons.person)),
                  const SizedBox(height: 15),
                  TextField(controller: _emailController, decoration: _inputDecoration("Email", Icons.email)),
                  const SizedBox(height: 15),
                  _dropdown("Select Role", roles, selectedRole, (val) => setState(() => selectedRole = val)),
                  const SizedBox(height: 15),
                  
                  // VISIBILITY LOGIC: Show academic fields only if Student is selected
                  if (isStudent) ...[
                    TextField(controller: _rollNoController, decoration: _inputDecoration("Roll No", Icons.numbers)),
                    const SizedBox(height: 15),
                    _dropdown("Select Department", departments, selectedDepartment, (val) => setState(() => selectedDepartment = val)),
                    const SizedBox(height: 15),
                    _dropdown("Select Course", courses, selectedCourse, (val) => setState(() => selectedCourse = val)),
                    const SizedBox(height: 15),
                    _dropdown("Select Semester", semesters, selectedSemester, (val) => setState(() => selectedSemester = val)),
                    const SizedBox(height: 15),
                  ],

                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _inputDecoration("Password", Icons.lock).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _registerUser,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff4e73df), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text("Register", style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account?"),
                      TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const Login())), child: const Text("Login", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff4e73df)))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xff4e73df)),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
    );
  }

  Widget _dropdown(String hint, List<String> items, String? value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: _inputDecoration(hint, Icons.arrow_drop_down),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}
