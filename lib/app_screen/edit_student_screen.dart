import 'dart:convert';
import 'package:flutter/material.dart';
import '../model/student_model.dart';
import 'package:http/http.dart' as http;

String ipA = '192.168.31.33'; // ipconf

class EditStudentScreen extends StatefulWidget {
  final Student? student;
  const EditStudentScreen({super.key, this.student});
  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  Student? student;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  String dropdownValue = "";
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    student = widget.student!;
    codeController.text = student!.studentId;
    nameController.text = student!.studentName;
    dropdownValue = student!.gender;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Student"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await updateStudent(
                Student(
                  studentId: student!.studentId,
                  studentName: nameController.text,
                  gender: dropdownValue,
                ),
              );
              if (rt != 0) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextField(
              controller: codeController,
              enabled: false,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Student Id',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Student Name',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: dropdownValue,
              onChanged: (String? value) {
                setState(() {
                  dropdownValue = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(),
              ),
              items: ['F', 'M'].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [const SizedBox(width: 10), Text(value)],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

Future<int> updateStudent(Student student) async {
  final response = await http.put(
    Uri.parse('http://${ipA}:80/api/student.php?student_code=${student.studentId}'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'student_id': student.studentId,
      'student_name': student.studentName,
      'gender': student.gender,
    }),
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to update student.');
  }
}
