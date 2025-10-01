import 'dart:convert';
import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lab7/model/student_model.dart';

String ipA = '10.86.253.14'; // ipconf

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});
  @override
  State<AddCourseScreen> createState() => _AddCourseScreen();
}

class _AddCourseScreen extends State<AddCourseScreen> {
  Course? course;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController creditController = TextEditingController();
  @override
  void initState() {
    print("initState"); // for test
    course = Course(courseId: "", courseName: "", courseCredit: "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add course'),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await addCourse(
                Course(
                  courseId: course!.courseId,
                  courseName: nameController.text,
                  courseCredit: creditController.text,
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
              keyboardType: TextInputType.number,
              enabled: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Coures Code',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: creditController, // ✅ เปลี่ยนเป็น TextField
              keyboardType: TextInputType.number, // ✅ แสดงคีย์บอร์ดตัวเลข
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Credit (หน่วยกิต)',
                hintText: 'กรอกจำนวนหน่วยกิต เช่น 3',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<int> addCourse(Course course) async {
  final response = await http.post(
    Uri.parse('http://${ipA}:80/api/course.php'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_id': course.courseId,
      'course_name': course.courseName,
      'course_credit': course.courseCredit,
    }),
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to update course.');
  }
}
