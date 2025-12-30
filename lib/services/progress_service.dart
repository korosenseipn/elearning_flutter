import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 📄 Référence du document de progression
  DocumentReference<Map<String, dynamic>> _progressDoc(
    String userId,
    String courseId,
  ) {
    return _db
        .collection('user_progress')
        .doc(userId)
        .collection('courses')
        .doc(courseId);
  }

  /// ✅ Créer la progression si elle n’existe pas
  Future<void> ensureProgressDoc({
    required String userId,
    required String courseId,
  }) async {
    final ref = _progressDoc(userId, courseId);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'completedLessons': <String>[],
        'progress': 0,
        'lastLessonId': '',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// 📡 Stream de progression d’un cours
  Stream<Map<String, dynamic>?> progressStream({
    required String userId,
    required String courseId,
  }) {
    return _progressDoc(userId, courseId)
        .snapshots()
        .map((d) => d.data());
  }

  /// ✅ VALIDER UNE LEÇON (APRÈS QUIZ RÉUSSI)
  /// + 🏆 Générer un certificat si progression = 100 %
  Future<void> markLessonCompleted({
    required String userId,
    required String courseId,
    required String lessonId,
    required int totalLessons,
  }) async {
    if (totalLessons <= 0) return;

    final ref = _progressDoc(userId, courseId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);

      final List<String> completedLessons =
          List<String>.from(snap.data()?['completedLessons'] ?? []);

      // 🔒 éviter doublon
      if (!completedLessons.contains(lessonId)) {
        completedLessons.add(lessonId);
      }

      final int progress = ((completedLessons.length / totalLessons) * 100)
          .round()
          .clamp(0, 100);

      // 🔄 Mise à jour progression
      tx.set(
        ref,
        {
          'completedLessons': completedLessons,
          'progress': progress,
          'lastLessonId': lessonId,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      // 🏆 CERTIFICAT AUTOMATIQUE SI TERMINÉ
      if (progress == 100) {
        final certQuery = await _db
            .collection('certificates')
            .where('userId', isEqualTo: userId)
            .where('courseId', isEqualTo: courseId)
            .limit(1)
            .get();

        if (certQuery.docs.isEmpty) {
          final userDoc =
              await _db.collection('users').doc(userId).get();
          final courseDoc =
              await _db.collection('courses').doc(courseId).get();

          await _db.collection('certificates').add({
            'userId': userId,
            'courseId': courseId,
            'userEmail': userDoc.data()?['email'] ?? '',
            'courseTitle': courseDoc.data()?['title'] ?? '',
            'issuedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    });
  }

  /// 📘 Progression globale des cours d’un étudiant
  Stream<List<Map<String, dynamic>>> myCoursesProgressStream(
    String userId,
  ) {
    return _db
        .collection('user_progress')
        .doc(userId)
        .collection('courses')
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        final data = d.data();
        return {
          'courseId': d.id,
          'progress': data['progress'] ?? 0,
          'completedLessons': data['completedLessons'] ?? <String>[],
          'lastLessonId': data['lastLessonId'] ?? '',
        };
      }).toList();
    });
  }
}
