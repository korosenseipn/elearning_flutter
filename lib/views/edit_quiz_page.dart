import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditQuizPage extends StatefulWidget {
  final String lessonId;
  final String quizId;

  const EditQuizPage({
    super.key,
    required this.lessonId,
    required this.quizId,
  });

  @override
  State<EditQuizPage> createState() => _EditQuizPageState();
}

class _EditQuizPageState extends State<EditQuizPage> {
  final questionCtrl = TextEditingController();
  final optionCtrls = List.generate(4, (_) => TextEditingController());
  int correctIndex = 0;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance
        .collection('lessons')
        .doc(widget.lessonId)
        .collection('quiz')
        .doc(widget.quizId)
        .get()
        .then((doc) {
      final d = doc.data()!;
      questionCtrl.text = d['question'];
      for (int i = 0; i < d['options'].length; i++) {
        optionCtrls[i].text = d['options'][i];
      }
      correctIndex = d['correctIndex'];
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le quiz")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(controller: questionCtrl, decoration: const InputDecoration(labelText: "Question")),
            const SizedBox(height: 12),
            ...List.generate(4, (i) {
              return RadioListTile(
                value: i,
                groupValue: correctIndex,
                title: TextField(
                  controller: optionCtrls[i],
                  decoration: InputDecoration(labelText: "Option ${i + 1}"),
                ),
                onChanged: (v) => setState(() => correctIndex = v!),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Enregistrer"),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('lessons')
                    .doc(widget.lessonId)
                    .collection('quiz')
                    .doc(widget.quizId)
                    .update({
                  'question': questionCtrl.text,
                  'options': optionCtrls.map((e) => e.text).toList(),
                  'correctIndex': correctIndex,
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
