import 'package:flutter/material.dart';
import '../data/note_repository.dart';
import 'login_screen.dart';
import 'note_record_screen.dart';
import 'note_detail_screen.dart';

class NotesListScreen extends StatefulWidget {
  final int userId;
  final String login;

  const NotesListScreen({
    super.key,
    required this.userId,
    required this.login,
  });

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _noteRepo = NoteRepository();
  late Future<List<Map<String, Object?>>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  void _loadNotes() {
    _notesFuture = _noteRepo.getNotesByUser(widget.userId);
  }

  Future<void> _addDummyNote() async {
    final now = DateTime.now().toIso8601String();
    await _noteRepo.createNote(
      userId: widget.userId,
      filePath: 'dummy_path_$now',
      createdAt: now,
      transcript: 'Empty note (test)',
    );
    setState(_loadNotes);
  }

  Future<void> _openRecordScreen() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteRecordScreen(userId: widget.userId),
      ),
    );
    if (created == true) {
      setState(_loadNotes);
    }
  }


  Future<void> _deleteNote(int id) async {
    await _noteRepo.deleteNote(id);
    setState(_loadNotes);
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notes for ${widget.login}'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Notes error: ${snapshot.error}');
          }
          if (snapshot.hasData) {
            debugPrint('Notes data: ${snapshot.data}');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notes = snapshot.data ?? [];
          if (notes.isEmpty) {
            return const Center(child: Text('No notes yet'));
          }
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              final createdAt = note['created_at'] as String;
              final transcript = (note['transcript'] as String?) ?? '';
              final id = note['id'] as int;

              return ListTile(
                title: Text(
                  transcript.isEmpty ? 'Voice note #$id' : transcript,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(createdAt),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteNote(id),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NoteDetailScreen(
                        note: note,
                        userId: widget.userId,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
                builder: (_) => NoteRecordScreen(userId: widget.userId)),
          );
          if (created == true) setState(_loadNotes);
        },
        child: const Icon(Icons.mic),
      ),
    );
  }
}
