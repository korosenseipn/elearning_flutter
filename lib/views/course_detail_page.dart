import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/course_model.dart';
import '../models/lesson_model.dart';
import '../services/lesson_service.dart';
import '../services/progress_service.dart';
import '../services/user_service.dart';
import '../viewmodels/course_viewmodel.dart';
import 'add_lesson_page.dart';
import 'lesson_detail_page.dart';

class CourseDetailPage extends StatelessWidget {
  final CourseModel course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final lessonService = LessonService();
    final progressService = ProgressService();
    final userService = UserService();
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<String?>(
      stream: userService.roleStream(),
      builder: (context, roleSnap) {
        final isAdmin = roleSnap.data == 'admin';
        final isStudent = roleSnap.data == 'student';
        final courseVM = context.read<CourseViewModel>();

        if (isStudent && user != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            progressService.ensureProgressDoc(
              userId: user.uid,
              courseId: course.id,
            );
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(course.title),
            actions: [
              if (isAdmin)
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Supprimer le cours"),
                        content: const Text(
                            "Confirmer la suppression du cours ?"),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text("Annuler"),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text("Supprimer"),
                          ),
                        ],
                      ),
                    );

                    if (ok == true) {
                      await courseVM.deleteCourse(course.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
            ],
          ),

          floatingActionButton: isAdmin
              ? FloatingActionButton(
                  child: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddLessonPage(courseId: course.id),
                      ),
                    );
                  },
                )
              : null,

          body: StreamBuilder<List<LessonModel>>(
            stream: lessonService.lessonsStreamByCourse(course.id),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              final lessons = snap.data!;
              if (lessons.isEmpty) {
                return const Center(
                    child: Text("Aucune leçon pour ce cours."));
              }

              return ListView.separated(
                itemCount: lessons.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final l = lessons[i];

                  return ListTile(
                    leading: CircleAvatar(
                      child: Text("${l.order}"),
                    ),
                    title: Text(l.title),
                    subtitle: Text(
                      l.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // ➡️ OUVRIR LEÇON
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LessonDetailPage(
                            lessonId: l.id,
                            courseId: course.id,
                            totalLessons: lessons.length,
                            isAdmin: isAdmin,
                          ),
                        ),
                      );
                    },

                    // ✏️🗑 ADMIN
                    trailing: isAdmin
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blue),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddLessonPage(
                                        courseId: course.id,
                                        lessonToEdit: l,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () async {
                                  await lessonService
                                      .deleteLesson(l.id);
                                },
                              ),
                            ],
                          )
                        : null,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
