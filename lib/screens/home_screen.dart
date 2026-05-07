import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage.dart';
import 'edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    notes = await StorageService.getNotes();
    setState(() {});
  }

  Future<void> saveNotes() async {
    await StorageService.saveNotes(notes);
    setState(() {});
  }

  void deleteNote(String id) async {
    notes.removeWhere((e) => e.id == id);
    await saveNotes();
  }

  void openAdd() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditScreen()),
    );

    if (result != null) {
      notes.add(result);
      await saveNotes();
    }
  }

  void openEdit(Note note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditScreen(note: note)),
    );

    if (result != null) {
      int index = notes.indexWhere((e) => e.id == result.id);
      notes[index] = result;
      await saveNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("2224802010702 - Notes App")),
      body: notes.isEmpty
          ? const Center(child: Text("No notes yet"))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Dismissible(
                  key: Key(note.id),
                  background: Container(color: Colors.red),
                  confirmDismiss: (_) async {
                    final confirm = await showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Delete note?"),
                        content: const Text(
                          "Are you sure you want to delete this note?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );
                    return confirm == true;
                  },
                  onDismissed: (_) => deleteNote(note.id),
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: ListTile(
                      title: Text(
                        note.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        note.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        note.createdAt,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () => openEdit(note),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }
}
