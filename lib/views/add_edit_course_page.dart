import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../viewmodels/course_viewmodel.dart';

class AddEditCoursePage extends StatefulWidget {
  final CourseModel? course;

  const AddEditCoursePage({super.key, this.course});

  @override
  State<AddEditCoursePage> createState() => _AddEditCoursePageState();
}

class _AddEditCoursePageState extends State<AddEditCoursePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late String _level;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl =
        TextEditingController(text: widget.course?.title ?? '');
    _descCtrl =
        TextEditingController(text: widget.course?.description ?? '');
    _level = widget.course?.level ?? 'Débutant';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<CourseViewModel>(context, listen: false);
    final isEdit = widget.course != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "✏️ Modifier le cours" : "➕ Ajouter un cours"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: "Titre",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ obligatoire" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ obligatoire" : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _level,
                items: const [
                  DropdownMenuItem(
                      value: "Débutant", child: Text("Débutant")),
                  DropdownMenuItem(
                      value: "Intermédiaire",
                      child: Text("Intermédiaire")),
                  DropdownMenuItem(
                      value: "Avancé", child: Text("Avancé")),
                ],
                onChanged: (v) => _level = v ?? _level,
                decoration: const InputDecoration(
                  labelText: "Niveau",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),

              ElevatedButton.icon(
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label:
                    Text(isEdit ? "Enregistrer" : "Créer le cours"),
                onPressed: _loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => _loading = true);

                        if (isEdit) {
                          await vm.updateCourse(
                            id: widget.course!.id,
                            title: _titleCtrl.text.trim(),
                            description:
                                _descCtrl.text.trim(),
                            level: _level,
                          );
                        } else {
                          await vm.addCourse(
                            title: _titleCtrl.text.trim(),
                            description:
                                _descCtrl.text.trim(),
                            level: _level,
                          );
                        }

                        if (!mounted) return;
                        setState(() => _loading = false);
                        Navigator.pop(context);
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
