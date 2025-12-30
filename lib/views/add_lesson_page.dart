import 'package:flutter/material.dart';
import '../models/lesson_model.dart';
import '../services/lesson_service.dart';

class AddLessonPage extends StatefulWidget {
  final String courseId;
  final LessonModel? lessonToEdit;

  const AddLessonPage({
    super.key,
    required this.courseId,
    this.lessonToEdit,
  });

  @override
  State<AddLessonPage> createState() => _AddLessonPageState();
}

class _AddLessonPageState extends State<AddLessonPage> {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();
  final youtubeCtrl = TextEditingController();
  final orderCtrl = TextEditingController();

  final lessonService = LessonService();

  @override
  void initState() {
    super.initState();

    if (widget.lessonToEdit != null) {
      titleCtrl.text = widget.lessonToEdit!.title;
      contentCtrl.text = widget.lessonToEdit!.content;
      youtubeCtrl.text = widget.lessonToEdit!.youtubeUrl;
      orderCtrl.text = widget.lessonToEdit!.order.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.lessonToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Modifier la leçon" : "Ajouter une leçon"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleCtrl,
              decoration:
                  const InputDecoration(labelText: "Titre"),
            ),
            TextField(
              controller: contentCtrl,
              decoration:
                  const InputDecoration(labelText: "Contenu"),
            ),
            TextField(
              controller: youtubeCtrl,
              decoration: const InputDecoration(
                labelText: "Lien YouTube",
              ),
            ),
            TextField(
              controller: orderCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: "Ordre"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: Text(isEdit ? "Mettre à jour" : "Ajouter"),
              onPressed: () async {
                if (isEdit) {
                  await lessonService.updateLesson(
                    lessonId: widget.lessonToEdit!.id,
                    title: titleCtrl.text,
                    content: contentCtrl.text,
                    youtubeUrl: youtubeCtrl.text,
                    order: int.parse(orderCtrl.text),
                  );
                } else {
                  await lessonService.addLesson(
                    courseId: widget.courseId,
                    title: titleCtrl.text,
                    content: contentCtrl.text,
                    youtubeUrl: youtubeCtrl.text,
                    order: int.parse(orderCtrl.text),
                  );
                }

                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
