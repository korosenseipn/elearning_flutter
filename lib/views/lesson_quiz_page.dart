import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/progress_service.dart';

class LessonQuizPage extends StatefulWidget {
  final String lessonId;
  final String courseId;
  final int totalLessons;

  const LessonQuizPage({
    super.key,
    required this.lessonId,
    required this.courseId,
    required this.totalLessons,
  });

  @override
  State<LessonQuizPage> createState() => _LessonQuizPageState();
}

class _LessonQuizPageState extends State<LessonQuizPage> {
  final Map<String, int> answers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quiz")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('lessons')
            .doc(widget.lessonId)
            .collection('quiz')
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(
              child: Text("Aucun quiz disponible pour cette leçon."),
            );
          }

          final questions = snap.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...questions.map((q) {
                final data = q.data() as Map<String, dynamic>;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          data['question'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ...List.generate(
                        data['options'].length,
                        (i) => RadioListTile<int>(
                          value: i,
                          groupValue: answers[q.id],
                          title: Text(data['options'][i]),
                          onChanged: (v) {
                            setState(() {
                              answers[q.id] = v!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 20),

              ElevatedButton(
                child: const Text("Valider le quiz (80% requis)"),
                onPressed: () async {
                  int score = 0;

                  for (var q in questions) {
                    final data = q.data() as Map<String, dynamic>;
                    if (answers[q.id] == data['correctIndex']) {
                      score++;
                    }
                  }

                  final percent = score / questions.length;

                  if (percent >= 0.8) {
                    final user = FirebaseAuth.instance.currentUser!;
                    final progressService = ProgressService();

                    // ✅ validation officielle de la leçon
                    await progressService.markLessonCompleted(
                      userId: user.uid,
                      courseId: widget.courseId,
                      lessonId: widget.lessonId,
                      totalLessons: widget.totalLessons,
                    );

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "🎉 Quiz réussi (${(percent * 100).toInt()}%)",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );

                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "❌ Échec (${(percent * 100).toInt()}%) – 80% requis",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
