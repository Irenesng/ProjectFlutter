import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';
import '../model/note_model.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Title dan Description tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final now = DateTime.now();

    // PENTING: Buat objek Note yang valid (tidak null)
    final Note newNote = Note(
      id: null,                  // id akan diisi DB
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );

    // Dispatch event dengan Note yang valid
    context.read<NoteBloc>().add(AddNote(newNote));

    // Kembali ke list (biar state NotesLoaded me-refresh list)
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Color customOrange = Colors.orange.shade700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Notes', style: TextStyle(color: Colors.white)),
        backgroundColor: customOrange,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
