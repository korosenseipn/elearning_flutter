import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminStudentsProgressPage extends StatelessWidget {
  const AdminStudentsProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Progression des étudiants")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('users')
            .where('role', isEqualTo: 'student')
            .snapshots(),
        builder: (context, usersSnap) {
          if (!usersSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = usersSnap.data!.docs;

          return ListView(
            children: students.map((userDoc) {
              final userId = userDoc.id;
              final email = userDoc.data()['email'];

              return ExpansionTile(
                title: Text(email),
                children: [
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: db
                        .collection('user_progress')
                        .doc(userId)
                        .collection('courses')
                        .snapshots(),
                    builder: (context, courseSnap) {
                      if (!courseSnap.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        );
                      }

                      final courses = courseSnap.data!.docs;

                      if (courses.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text("Aucun cours commencé."),
                        );
                      }

                      return Column(
                        children: courses.map((courseProgressDoc) {
                          final courseId = courseProgressDoc.id;
                          final completedLessons =
                              List<String>.from(courseProgressDoc
                                      .data()['completedLessons'] ??
                                  []);
                          final progress =
                              (courseProgressDoc.data()['progress'] ?? 0)
                                  .toInt();

                          return FutureBuilder<
                              DocumentSnapshot<Map<String, dynamic>>>(
                            future: db
                                .collection('courses')
                                .doc(courseId)
                                .get(),
                            builder: (context, courseSnap) {
                              final courseTitle =
                                  courseSnap.data?.data()?['title'] ??
                                      courseId;

                              return ExpansionTile(
                                title: Text(courseTitle),
                                subtitle:
                                    Text("Progression : $progress%"),
                                children: [
                                  StreamBuilder<
                                      QuerySnapshot<Map<String, dynamic>>>(
                                    stream: db
                                        .collection('lessons')
                                        .where('courseId',
                                            isEqualTo: courseId)
                                        .orderBy('order')
                                        .snapshots(),
                                    builder: (context, lessonSnap) {
                                      if (!lessonSnap.hasData) {
                                        return const Padding(
                                          padding: EdgeInsets.all(12),
                                          child:
                                              CircularProgressIndicator(),
                                        );
                                      }

                                      final lessons =
                                          lessonSnap.data!.docs;

                                      return Column(
                                        children: lessons.map((lessonDoc) {
                                          final lessonId = lessonDoc.id;
                                          final lessonTitle =
                                              lessonDoc.data()['title'];
                                          final done = completedLessons
                                              .contains(lessonId);

                                          return ListTile(
                                            leading: Icon(
                                              done
                                                  ? Icons.check_circle
                                                  : Icons
                                                      .radio_button_unchecked,
                                              color: done
                                                  ? Colors.green
                                                  : Colors.grey,
                                            ),
                                            title: Text(lessonTitle),
                                            subtitle: Text(
                                              done
                                                  ? "Leçon validée"
                                                  : "Quiz non réussi",
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
