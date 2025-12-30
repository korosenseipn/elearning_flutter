import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddQuizPage extends StatefulWidget {
  final String lessonId;

  const AddQuizPage({
    super.key,
    required this.lessonId,
  });

  @override
  State<AddQuizPage> createState() => _AddQuizPageState();
}

class _AddQuizPageState extends State<AddQuizPage> {
  final questionCtrl = TextEditingController();
  final List<TextEditingController> optionCtrls =
      List.generate(4, (_) => TextEditingController());

  int correctIndex = 0;
  String? editingQuizId;
  bool loading = false;

  CollectionReference get quizRef => FirebaseFirestore.instance
      .collection('lessons')
      .doc(widget.lessonId)
      .collection('quiz');

  // ================= SAVE / UPDATE =================
  Future<void> saveQuiz() async {
    if (questionCtrl.text.isEmpty ||
        optionCtrls.any((c) => c.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Tous les champs sont requis")),
      );
      return;
    }

    setState(() => loading = true);

    final data = {
      'question': questionCtrl.text.trim(),
      'options': optionCtrls.map((c) => c.text.trim()).toList(),
      'correctIndex': correctIndex,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (editingQuizId == null) {
        await quizRef.add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await quizRef.doc(editingQuizId).update(data);
      }

      resetForm();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Quiz enregistré")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }

    setState(() => loading = false);
  }

  // ================= LOAD FOR EDIT =================
  void loadQuizForEdit(String id, Map<String, dynamic> data) {
    questionCtrl.text = data['question'];
    final List opts = data['options'];
    for (int i = 0; i < optionCtrls.length; i++) {
      optionCtrls[i].text = opts[i];
    }

    setState(() {
      correctIndex = data['correctIndex'];
      editingQuizId = id;
    });
  }

  // ================= RESET =================
  void resetForm() {
    questionCtrl.clear();
    for (final c in optionCtrls) {
      c.clear();
    }
    correctIndex = 0;
    editingQuizId = null;
    setState(() {});
  }

  @override
  void dispose() {
    questionCtrl.dispose();
    for (final c in optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des quiz"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ================= QUESTION =================
            TextField(
              controller: questionCtrl,
              decoration: const InputDecoration(
                labelText: "Question",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // ================= OPTIONS =================
            ...List.generate(4, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RadioListTile<int>(
                  value: i,
                  groupValue: correctIndex,
                  onChanged: (v) => setState(() => correctIndex = v!),
                  title: TextField(
                    controller: optionCtrls[i],
                    decoration: InputDecoration(
                      labelText: "Option ${i + 1}",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            // ================= ACTION BUTTONS =================
            ElevatedButton(
              onPressed: loading ? null : saveQuiz,
              child: Text(
                editingQuizId == null
                    ? "Ajouter le quiz"
                    : "Mettre à jour le quiz",
              ),
            ),

            if (editingQuizId != null)
              TextButton(
                onPressed: resetForm,
                child: const Text("Annuler la modification"),
              ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            // ================= QUIZ LIST =================
            StreamBuilder<QuerySnapshot>(
              stream: quizRef.orderBy('createdAt').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final quizzes = snap.data!.docs;

                if (quizzes.isEmpty) {
                  return const Center(
                      child: Text("Aucun quiz ajouté"));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: quizzes.length,
                  itemBuilder: (context, i) {
                    final q = quizzes[i];
                    final data =
                        q.data() as Map<String, dynamic>;

                    return Card(
                      margin:
                          const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(data['question']),
                        subtitle: Text(
                          "Réponse correcte : "
                          "${data['options'][data['correctIndex']]}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue),
                              onPressed: () =>
                                  loadQuizForEdit(
                                      q.id, data),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () async {
                                await q.reference.delete();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
