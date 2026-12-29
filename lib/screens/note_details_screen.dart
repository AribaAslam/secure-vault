import 'package:flutter/material.dart';
import '../main.dart';
import '../services/database_service.dart';

class NoteDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> note;

  const NoteDetailsScreen({
    super.key,
    required this.note,
  });

  @override
  State<NoteDetailsScreen> createState() =>
      _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  late TextEditingController titleController;
  late TextEditingController detailsController;

  late String category;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.note['title'],
    );

    detailsController = TextEditingController(
      text: widget.note['details'],
    );

    category = widget.note['category'];
  }

  // Update note
  Future<void> updateNote() async {
    if (titleController.text.trim().isEmpty ||
        detailsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    await DatabaseService.updateNote(
      widget.note['id'],
      {
        'title': titleController.text.trim(),
        'category': category,
        'details': detailsController.text.trim(),
        'createdAt': widget.note['createdAt'],
      },
    );

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  // Delete note
  Future<void> deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Note?'),
          content: const Text(
            'Are you sure you want to delete this note?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await DatabaseService.deleteNote(widget.note['id']);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    titleController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Details'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isEditing = !isEditing;
              });
            },
            icon: Icon(
              isEditing ? Icons.close : Icons.edit_outlined,
            ),
            tooltip: isEditing ? 'Cancel editing' : 'Edit note',
          ),
          IconButton(
            onPressed: deleteNote,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
            tooltip: 'Delete note',
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TITLE',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: titleController,
              readOnly: !isEditing,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'CATEGORY',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            if (isEditing)
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Notes',
                  'Wi-Fi Details',
                  'PINs',
                  'Personal Records',
                  'Office',
                ].map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      category = value;
                    });
                  }
                },
              )
            else
              Text(
                category,
                style: const TextStyle(fontSize: 16),
              ),

            const SizedBox(height: 25),

            const Text(
              'PRIVATE NOTE',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: detailsController,
              readOnly: !isEditing,
              maxLines: 10,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            if (isEditing)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: updateNote,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}