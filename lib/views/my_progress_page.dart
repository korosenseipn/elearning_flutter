import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/pdf_certificate_service.dart';

class MyProgressPage extends StatelessWidget {
  const MyProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("📈 Ma Progression"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('user_progress')
            .doc(uid)
            .collection('courses')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Aucune progression trouvée"),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final int progressInt = doc['progress']; // 0 → 100
              final double progress = progressInt / 100;

              return _ProgressCard(
                courseId: doc.id,
                progress: progress,
              );
            },
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String courseId;
  final double progress;

  const _ProgressCard({
    required this.courseId,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toInt();
    final completed = percent == 100;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 TITRE DU COURS
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('courses')
                  .doc(courseId)
                  .get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text("Chargement...");
                }

                final data =
                    snapshot.data!.data() as Map<String, dynamic>?;
                final title = data?['title'] ?? 'Cours';

                return Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("$percent % complété"),

                if (completed)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("Certificat"),
                    onPressed: () async {
                      final user =
                          FirebaseAuth.instance.currentUser!;

                      await PdfCertificateService.generateAndDownload(
                        context: context,
                        userEmail: user.email ?? "Utilisateur",
                        courseTitle:
                            await _getCourseTitle(courseId),
                        issuedAt: DateTime.now(),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔁 Récupérer le titre du cours (pour le PDF)
  Future<String> _getCourseTitle(String courseId) async {
    final snap = await FirebaseFirestore.instance
        .collection('courses')
        .doc(courseId)
        .get();

    return snap.data()?['title'] ?? 'Cours';
  }
}
