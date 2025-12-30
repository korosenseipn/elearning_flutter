import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseService {
  final _db = FirebaseFirestore.instance;

  Stream<List<CourseModel>> streamCourses() {
    return _db.collection('courses').snapshots().map(
          (snap) => snap.docs
              .map((d) => CourseModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> addCourse({
    required String title,
    required String description,
    required String level,
  }) async {
    await _db.collection('courses').add({
      'title': title,
      'description': description,
      'level': level,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCourse(String id) async {
    await _db.collection('courses').doc(id).delete();
  }
}
