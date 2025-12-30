import 'package:cloud_firestore/cloud_firestore.dart';

class LessonModel {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final String youtubeUrl;
  final int order;
  final DateTime? createdAt;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.youtubeUrl,
    required this.order,
    this.createdAt,
  });

  factory LessonModel.fromMap(String id, Map<String, dynamic> data) {
    return LessonModel(
      id: id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      youtubeUrl: data['youtubeUrl'] ?? '',
      order: (data['order'] as num?)?.toInt() ?? 0,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'content': content,
      'youtubeUrl': youtubeUrl,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
