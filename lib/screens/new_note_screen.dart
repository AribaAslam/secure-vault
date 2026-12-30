import 'package:flutter/material.dart';
import '../services/database_service.dart';

class NewNoteScreen extends StatefulWidget {
  const NewNoteScreen({super.key});

  @override
  State<NewNoteScreen> createState() => _NewNoteScreenState();
}

class _NewNoteScreenState extends State<NewNoteScreen> {
  final titleController = TextEditingController();
  final noteController = TextEditingController();

  String category = 'Notes';

  // Save note in database
  Future<void> saveNote() async {
    if (titleController.text.trim().isEmpty ||
        noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    try {
      await DatabaseService.insertNote({
        'title': titleController.text.trim(),
        'category': category,
        'details': noteController.text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note saved successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving note: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New note'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TITLE'),
            const SizedBox(height: 10),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                hintText: 'Note title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text('CATEGORY'),
            const SizedBox(height: 10),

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
            ),

            const SizedBox(height: 25),

            const Text('PRIVATE NOTE'),
            const SizedBox(height: 10),

            TextField(
              controller: noteController,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'Write your private note here...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.lock_outline,
                    color: Color(0xFF66917D),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Stored on this device',
                    style: TextStyle(
                      color: Color(0xFF66917D),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Only you can access this note'),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveNote,
                icon: const Icon(Icons.check),
                label: const Text('Save Note'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF795581),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}