import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lesson_model.dart';

class LessonService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<LessonModel>> lessonsStreamByCourse(String courseId) {
    return _db
        .collection('lessons')
        .where('courseId', isEqualTo: courseId)
        .orderBy('order')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => LessonModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> addLesson({
    required String courseId,
    required String title,
    required String content,
    required String youtubeUrl,
    required int order,
  }) async {
    await _db.collection('lessons').add({
      'courseId': courseId,
      'title': title,
      'content': content,
      'youtubeUrl': youtubeUrl,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLesson({
    required String lessonId,
    required String title,
    required String content,
    required String youtubeUrl,
    required int order,
  }) async {
    await _db.collection('lessons').doc(lessonId).update({
      'title': title,
      'content': content,
      'youtubeUrl': youtubeUrl,
      'order': order,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteLesson(String lessonId) async {
    await _db.collection('lessons').doc(lessonId).delete();
  }
}
