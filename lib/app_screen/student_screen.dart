import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lab7/app_screen/add_student_screen.dart';
import 'package:lab7/app_screen/edit_student_screen.dart';
import 'package:lab7/model/student_model.dart';

String ipA = '192.168.31.33'; // ipconf

class StudentScreen extends StatefulWidget {
  static const routeName = '/student';
  const StudentScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _StudentScreenState();
  }
}

class _StudentScreenState extends State<StudentScreen> {
  // ตัวแปรสำหรับเก็บข้อมูลนักเรียน (ดึงมาจาก API)
  late Future<List<Student>> students;

  @override
  void initState() {
    print("initState"); // สำหรับ debugdata
    super.initState();
    students = fetchStudents();
  }

  void _refreshData() {
    setState(() {
      print("setState"); // สำหรับ debug
      students = fetchStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    print("build"); // สำหรับ debug
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student'),
        actions: [IconButton(onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => AddStudentScreen()));
        }, icon: const Icon(Icons.add))],
      ),
      body: Center(
        child: FutureBuilder<List<Student>>(
          future: students, // future ที่ใช้ดึงข้อมูล
          builder: (context, snapshot) {
            print("builder"); // debug
            print(snapshot.connectionState); // debug

            // กำลังโหลดข้อมูล
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            // มีข้อมูลแล้ว
            if (snapshot.hasData) {
              return Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(100),
                    ),
                    child: Row(
                      children: [Text('Total ${snapshot.data!.length} items')],
                    ),
                  ),
                  // List แสดงข้อมูลนักเรียน
                  Expanded(
                    child: snapshot.data!.isNotEmpty
                        ? ListView.separated(
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(snapshot.data![index].studentName),
                                subtitle: Text(snapshot.data![index].studentId),
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditStudentScreen(
                                                  student: snapshot.data![index],
                                                ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        await showDialog(
                                          context: context,
                                          builder: (BuildContext context) =>
                                              AlertDialog(
                                                title: Text('Confirm Delete'),
                                                content: Expanded(
                                                  child: Text(
                                                    "Do you want to delete: ${snapshot
                                                            .data![index]
                                                            .studentId}",
                                                  ),
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    style: TextButton.styleFrom(
                                                      foregroundColor:
                                                          Colors.white,
                                                      backgroundColor:
                                                          Colors.redAccent,
                                                    ),
                                                    onPressed: () async {
                                                      await deleteStudent(
                                                        snapshot.data![index],
                                                      );
                                                      setState(() {
                                                        students =
                                                            fetchStudents();
                                                      });
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text('Delete'),
                                                  ),
                                                  TextButton(
                                                    style: TextButton.styleFrom(
                                                      foregroundColor:
                                                          Colors.white,
                                                      backgroundColor:
                                                          Colors.blueGrey,
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text('Close'),
                                                  ),
                                                ],
                                              ),
                                        );
                                      },
                                      icon: const Icon(Icons.delete),
                                    ),
                                  ],
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const Divider(),
                          )
                        : const Center(child: Text('No items')),
                  ),
                ],
              );
            } else if (snapshot.hasError) {
              // กรณี error
              return Text('${snapshot.error}');
            }

            // fallback กรณีไม่เข้าเงื่อนไขไหน
            return const CircularProgressIndicator();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _refreshData, // ปุ่ม refresh ดึงข้อมูลใหม่
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

// ฟังก์ชันดึงข้อมูลจาก API
Future<List<Student>> fetchStudents() async {
  final response = await http.get(
    Uri.parse('http://${ipA}:80/api/student.php'),
  );

  if (response.statusCode == 200) {
    // ใช้ compute เพื่อแปลง JSON ใน isolate แยก (ทำงาน background)
    return compute(parseStudents, response.body);
  } else {
    throw Exception('Failed to load Student');
  }
}

// ฟังก์ชันแปลง JSON String → List<Student>
List<Student> parseStudents(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Student>((json) => Student.fromJson(json)).toList();
}

Future<int> deleteStudent(Student student) async {
  final response = await http.delete(
    Uri.parse(
      'http://${ipA}:80/api/student.php?student_id=${student.studentId}',
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to delete student.');
  }
}
