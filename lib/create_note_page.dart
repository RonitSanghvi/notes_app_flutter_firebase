import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateNotePage extends StatefulWidget {
  final String? noteId;
  final String? initialTitle;
  final String? initialDescription;

  const CreateNotePage({
    super.key,
    this.noteId,
    this.initialTitle,
    this.initialDescription,
  });

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle ?? '');
    descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // Save or update note
  Future<void> _saveNote() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill both Title and Description"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("User not logged in!"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      CollectionReference notesRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('notes');

      if (widget.noteId == null) {
        // Create new note
        await notesRef.add({
          'title': titleController.text.trim(),
          'description': descriptionController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Note created successfully!"),
              backgroundColor: Colors.cyan,
            ),
          );
        }
        // Clear text fields after success
        titleController.clear();
        descriptionController.clear();
      } else {
        // Update existing note
        await notesRef.doc(widget.noteId).update({
          'title': titleController.text.trim(),
          'description': descriptionController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Note updated successfully!"),
              backgroundColor: Colors.cyan,
            ),
          );
        }
        if (mounted) Navigator.pop(context); // Go back after saving
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to save note: $error"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.noteId != null;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            // Title field
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Note Title",
                prefixIcon: const Icon(Icons.title, color: Colors.cyan),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.cyan, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Description field
            TextField(
              controller: descriptionController,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: "Note Description",
                alignLabelWithHint: true,
                prefixIcon: const Icon(Icons.description, color: Colors.cyan),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.cyan, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Save / Update button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                onPressed: _saveNote,
                child: Text(
                  isEditing ? "UPDATE NOTE" : "CREATE NOTE",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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
