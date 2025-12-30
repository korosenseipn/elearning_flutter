import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditLessonPage extends StatefulWidget {
  final String lessonId;
  const EditLessonPage({super.key, required this.lessonId});

  @override
  State<EditLessonPage> createState() => _EditLessonPageState();
}

class _EditLessonPageState extends State<EditLessonPage> {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();
  final youtubeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance
        .collection('lessons')
        .doc(widget.lessonId)
        .get()
        .then((doc) {
      final d = doc.data()!;
      titleCtrl.text = d['title'];
      contentCtrl.text = d['content'];
      youtubeCtrl.text = d['youtubeUrl'] ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier la leçon")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Titre")),
            TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: "Contenu")),
            TextField(controller: youtubeCtrl, decoration: const InputDecoration(labelText: "Lien YouTube")),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Enregistrer"),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('lessons')
                    .doc(widget.lessonId)
                    .update({
                  'title': titleCtrl.text,
                  'content': contentCtrl.text,
                  'youtubeUrl': youtubeCtrl.text,
                });

                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
