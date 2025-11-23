import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';
import '../model/note_model.dart';

class EditNoteScreen extends StatefulWidget {
  final int? id;
  final String? title;
  final String? content;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EditNoteScreen({
    super.key,
    this.id,
    this.title,
    this.content,
    this.createdAt,
    this.updatedAt,
  });

  @override
  EditNoteScreenState createState() => EditNoteScreenState();
}

class EditNoteScreenState extends State<EditNoteScreen> {
  Note? _note;
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Ambil extra dengan cara yang sesuai go_router versi baru
    final extra = GoRouterState.of(context).extra;

    // Bisa berupa Map<String, String> atau langsung Note
    String? extraTitle;
    String? extraContent;
    DateTime? extraCreatedAt;
    DateTime? extraUpdatedAt;

    if (extra is Map<String, String>) {
      extraTitle = extra['title'];
      extraContent = extra['content'];
    } else if (extra is Note) {
      extraTitle = extra.title;
      extraContent = extra.content;
      extraCreatedAt = extra.createdAt;
      extraUpdatedAt = extra.updatedAt;
    }

    // Bangun Note lokal dengan fallback aman (tanggal wajib ada)
    _note = Note(
      id: widget.id,
      title: extraTitle ?? widget.title ?? '',
      content: extraContent ?? widget.content ?? '',
      createdAt: widget.createdAt ?? extraCreatedAt ?? DateTime.now(),
      updatedAt: widget.updatedAt ?? extraUpdatedAt ?? DateTime.now(),
    );

    _titleController.text = _note?.title ?? '';
    _contentController.text = _note?.content ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  // Formatter sederhana tanpa dependency intl
  String _formatDate(DateTime dt) {
    // 12 Nov 2025 18:42
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final d = dt.day;
    final m = months[dt.month - 1];
    final y = dt.year;
    final hh = _two(dt.hour);
    final mm = _two(dt.minute);
    return '$d $m $y $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final Color customOrange = Colors.orange.shade700;
    final Color darkOrange = Colors.orange.shade900;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _note?.id == null ? 'Add Notes' : 'Edit Notes',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: customOrange,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Title
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Title',
                        labelStyle: TextStyle(color: customOrange),
                        filled: true,
                        fillColor: Colors.orange.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: customOrange),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Content
                    TextField(
                      controller: _contentController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        labelStyle: TextStyle(color: customOrange),
                        filled: true,
                        fillColor: Colors.orange.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: customOrange),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_note != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Created on: ${_formatDate(_note!.createdAt)}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Last updated: ${_formatDate(_note!.updatedAt)}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Save / Update
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.pressed)) {
                    return darkOrange;
                  }
                  return customOrange;
                }),
                foregroundColor: MaterialStateProperty.all(Colors.white),
                overlayColor: MaterialStateProperty.all(
                  Colors.orange.withOpacity(0.1),
                ),
                padding: MaterialStateProperty.all(
                  const EdgeInsets.symmetric(vertical: 16.0),
                ),
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                elevation: MaterialStateProperty.resolveWith((states) {
                  return states.contains(MaterialState.pressed) ? 2 : 4;
                }),
              ),
              onPressed: _saveNote,
              child: Text(
                _note?.id == null ? 'Add Notes' : 'Update Notes',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Title and Description cannot be empty!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final updatedNote = Note(
      id: _note?.id,
      title: title,
      content: content,
      createdAt: _note?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (updatedNote.id == null) {
      // Tambah baru
      context.read<NoteBloc>().add(AddNote(updatedNote));
    } else {
      // Update
      context.read<NoteBloc>().add(UpdateNote(updatedNote));
    }

    // Kembali ke halaman sebelumnya (mis. list)
    context.pop();

    // Kalau mau langsung lompat ke detail, pastikan sudah punya ID dari DB.
    // Misal kamu simpan ID di state setelah reload, baru panggil goNamed/ go:
    // if (updatedNote.id != null) {
    //   context.go('/detail-note/${updatedNote.id}', extra: updatedNote);
    // }
  }
}
