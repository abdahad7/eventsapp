import 'package:flutter/material.dart';

class CourseSemDeptDropdown extends StatefulWidget {
  const CourseSemDeptDropdown({super.key});

  @override
  State<CourseSemDeptDropdown> createState() =>
      _CourseSemDeptDropdownState();
}

class _CourseSemDeptDropdownState
    extends State<CourseSemDeptDropdown> {

  String? selectedDepartment;
  String? selectedCourse;
  String? selectedSemester;

  List<String> departmentList = ["IT", "Commerce", "Management"];

  Map<String, List<String>> courseMap = {
    "IT": ["BCA", "BSc IT"],
    "Commerce": ["BCom"],
    "Management": ["BBA"],
  };

  List<String> semesterList = [
    "Semester 1",
    "Semester 2",
    "Semester 3",
    "Semester 4",
    "Semester 5",
    "Semester 6",
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        DropdownButtonFormField<String>(
          initialValue: selectedDepartment,
          decoration: const InputDecoration(
            labelText: "Select Department",
            border: OutlineInputBorder(),
          ),
          items: departmentList
              .map((dept) => DropdownMenuItem(
            value: dept,
            child: Text(dept),
          ))
              .toList(),
          onChanged: (value) {
            setState(() {
              selectedDepartment = value;
              selectedCourse = null;
            });
          },
        ),

        const SizedBox(height: 15),

        DropdownButtonFormField<String>(
          initialValue: selectedCourse,
          decoration: const InputDecoration(
            labelText: "Select Course",
            border: OutlineInputBorder(),
          ),
          items: selectedDepartment == null
              ? []
              : courseMap[selectedDepartment]!
              .map((course) => DropdownMenuItem(
            value: course,
            child: Text(course),
          ))
              .toList(),
          onChanged: (value) {
            setState(() {
              selectedCourse = value;
            });
          },
        ),

        const SizedBox(height: 15),

        DropdownButtonFormField<String>(
          initialValue: selectedSemester,
          decoration: const InputDecoration(
            labelText: "Select Semester",
            border: OutlineInputBorder(),
          ),
          items: semesterList
              .map((sem) => DropdownMenuItem(
            value: sem,
            child: Text(sem),
          ))
              .toList(),
          onChanged: (value) {
            setState(() {
              selectedSemester = value;
            });
          },
        ),

      ],
    );
  }
}
