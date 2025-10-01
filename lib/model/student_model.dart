class Student {
  final String studentId;
  final String studentName;
  final String gender;

  Student({
    required this.studentId,
    required this.studentName,
    required this.gender,
  });

  // แปลง JSON → Object
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      studentId: json['student_id'], // ← แก้ให้ตรงกับ API
      studentName: json['student_name'],
      gender: json['gender'],
    );
  }
}

class Course {
  final String courseId;
  final String courseName;
  final String courseCredit;
  Course({
    required this.courseId,
    required this.courseName,
    required this.courseCredit
  });

  factory Course.fromJson(Map<String, dynamic> json){
    return Course(
      courseId : json['course_id'],
      courseName : json['course_name'],
      courseCredit : json['course_credit']
    );
  }
}

class ExamResult {
  final String courseId;
  final String studentId;
  final String examPoint;
  final String studentName;
  ExamResult({
    required this.courseId,
    required this.studentId,
    required this.examPoint,
    required this.studentName
  });
  factory ExamResult.fromJson(Map<String, dynamic> json){
    return ExamResult(
      courseId: json['course_id'], 
      studentId: json['student_id'], 
      examPoint: json['exam_point'], 
      studentName: json['student_name']);
  }
}

class ExamEndPoint {
  final String courseId;
  final String studentId;
  final String point;
  ExamEndPoint({
    required this.courseId,
    required this.studentId,
    required this.point
  });
  factory ExamEndPoint.fromJson(Map<String, dynamic> json){
    return ExamEndPoint(
      courseId: json['course_id'], 
      studentId: json['student_id'], 
      point: json['point']);
  }
}