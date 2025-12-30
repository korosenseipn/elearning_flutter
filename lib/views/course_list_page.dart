import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../services/user_service.dart';
import '../viewmodels/course_viewmodel.dart';

import 'add_edit_course_page.dart';
import 'course_detail_page.dart';

class CourseListPage extends StatelessWidget {
  const CourseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<CourseViewModel>(context);
    final userService = UserService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("📚 Cours"),
        centerTitle: true,
        actions: [
          // ➕ AJOUTER COURS (ADMIN)
          StreamBuilder<String?>(
            stream: userService.roleStream(),
            builder: (context, snap) {
              if (snap.data != 'admin') {
                return const SizedBox.shrink();
              }

              return IconButton(
                icon: const Icon(Icons.add),
                tooltip: "Ajouter un cours",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditCoursePage(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: vm.coursesStream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = snap.data ?? [];

          if (courses.isEmpty) {
            return const Center(child: Text("Aucun cours disponible"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];

              return _CourseCard(
                course: course,
                isAdminStream: userService.roleStream(),
              );
            },
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final Stream<String?> isAdminStream;

  const _CourseCard({
    required this.course,
    required this.isAdminStream,
  });

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<CourseViewModel>(context, listen: false);

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔝 HEADER
          InkWell(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailPage(course: course),
                ),
              );
            },
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.indigo.shade300],
                ),
              ),
              child: const Center(
                child: Icon(Icons.school, color: Colors.white, size: 46),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),

                Text(
                  course.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bar_chart, size: 14),
                        const SizedBox(width: 4),
                        Text(course.level),
                      ],
                    ),

                    // ✏️ 🗑 ACTIONS ADMIN
                    StreamBuilder<String?>(
                      stream: isAdminStream,
                      builder: (context, snap) {
                        if (snap.data != 'admin') {
                          return const SizedBox.shrink();
                        }

                        return Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditCoursePage(course: course),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                size: 20,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title:
                                        const Text("Supprimer le cours"),
                                    content: const Text(
                                        "Cette action est irréversible."),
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
                                  await vm.deleteCourse(course.id);
                                }
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
