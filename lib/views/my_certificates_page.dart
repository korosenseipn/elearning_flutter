import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/pdf_certificate_service.dart';

class MyCertificatesPage extends StatelessWidget {
  const MyCertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes certificats")),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: db
            .collection('user_progress')
            .doc(uid)
            .collection('courses')
            .where('progress', isEqualTo: 100)
            .get(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(
              child: Text("Aucun certificat obtenu pour le moment."),
            );
          }

          final completedCourses = snap.data!.docs;

          return ListView.builder(
            itemCount: completedCourses.length,
            itemBuilder: (context, index) {
              final progressDoc = completedCourses[index];
              final courseId = progressDoc.id;

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: db.collection('courses').doc(courseId).get(),
                builder: (context, courseSnap) {
                  if (!courseSnap.hasData) {
                    return const SizedBox();
                  }

                  final courseTitle =
                      courseSnap.data!.data()?['title'] ?? courseId;

                  return Card(
                    margin: const EdgeInsets.all(12),
                    child: ListTile(
                      leading: const Icon(Icons.verified, color: Colors.green),
                      title: Text(courseTitle),
                      subtitle: const Text("Cours complété à 100%"),
                      trailing: ElevatedButton(
                        child: const Text("Télécharger"),
                        onPressed: () async {
                          await PdfCertificateService.generateAndDownload(
                            context: context,
                            userEmail:
                                FirebaseAuth.instance.currentUser!.email ??
                                    "Utilisateur",
                            courseTitle: courseTitle,
                            issuedAt: DateTime.now(),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
