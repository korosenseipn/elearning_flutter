import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/youtube_player_widget.dart';
import 'lesson_quiz_page.dart';
import 'add_quiz_page.dart';

class LessonDetailPage extends StatefulWidget {
  final String lessonId;
  final String courseId;
  final int totalLessons;
  final bool isAdmin;

  const LessonDetailPage({
    super.key,
    required this.lessonId,
    required this.courseId,
    required this.totalLessons,
    required this.isAdmin,
  });

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  bool canAccessQuiz = false;

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() => canAccessQuiz = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leçon")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('lessons')
            .doc(widget.lessonId)
            .get(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final lesson = snap.data!.data() as Map<String, dynamic>;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                height: 250,
                child: YoutubePlayerWidget(
                  youtubeUrl: lesson['youtubeUrl'],
                ),
              ),
              const SizedBox(height: 20),

              if (widget.isAdmin)
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Gérer les quiz"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddQuizPage(lessonId: widget.lessonId),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                icon: const Icon(Icons.quiz),
                label: const Text("Passer au quiz"),
                onPressed: canAccessQuiz
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonQuizPage(
                              lessonId: widget.lessonId,
                              courseId: widget.courseId,
                              totalLessons: widget.totalLessons,
                            ),
                          ),
                        );
                      }
                    : null,
              ),

              if (!canAccessQuiz)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    "⏳ Regardez la vidéo pour débloquer le quiz",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
