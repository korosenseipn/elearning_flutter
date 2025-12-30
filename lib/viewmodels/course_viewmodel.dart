import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/course_model.dart';

class CourseViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 📡 Stream de tous les cours
  Stream<List<CourseModel>> get coursesStream {
    return _db.collection('courses').snapshots().map(
      (snapshot) {
        return snapshot.docs
            .map(
              (doc) => CourseModel.fromMap(
                doc.id,
                doc.data(),
              ),
            )
            .toList();
      },
    );
  }

  /// ➕ Ajouter un cours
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

  /// ✏️ Modifier un cours
  Future<void> updateCourse({
    required String id,
    required String title,
    required String description,
    required String level,
  }) async {
    await _db.collection('courses').doc(id).update({
      'title': title,
      'description': description,
      'level': level,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// 🗑 Supprimer un cours
  Future<void> deleteCourse(String id) async {
    // 🔴 Supprimer le cours
    await _db.collection('courses').doc(id).delete();

    // ⚠️ OPTIONNEL (recommandé) :
    // Supprimer aussi les progressions liées à ce cours
    final progressSnap = await _db
        .collectionGroup('courses')
        .where(FieldPath.documentId, isEqualTo: id)
        .get();

    for (final doc in progressSnap.docs) {
      await doc.reference.delete();
    }
  }
}
