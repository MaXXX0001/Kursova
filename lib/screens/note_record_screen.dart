import 'package:flutter/material.dart';
import '../data/note_repository.dart';
import '../services/audio_service.dart';

class NoteRecordScreen extends StatefulWidget {
  final int userId;

  const NoteRecordScreen({super.key, required this.userId});

  @override
  State<NoteRecordScreen> createState() => _NoteRecordScreenState();
}

class _NoteRecordScreenState extends State<NoteRecordScreen> {
  final AudioRecorderService _audioService = AudioRecorderService();
  final NoteRepository _noteRepo = NoteRepository();

  bool _isRecording = false;
  String? _currentPath;

  @override
  void initState() {
    super.initState();
    // _audioService.init();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    try {
      if (_isRecording) {
        final path = await _audioService.stopRecording();
        setState(() {
          _isRecording = false;
          _currentPath = path;
        });
        if (path != null) {
          final now = DateTime.now().toIso8601String();
          await _noteRepo.createNote(
            userId: widget.userId,
            filePath: path,
            createdAt: now,
            transcript: null,
          );
          if (mounted) Navigator.pop(context, true);
        }
      } else {
        final path = await _audioService.startRecording(widget.userId);
        if (path != null) {
          setState(() {
            _isRecording = true;
            _currentPath = path;
          });
        } else {
          debugPrint('Recording path is null');
        }
      }
    } catch (e, st) {
      debugPrint('Error in recording: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Recording error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = _isRecording ? 'Stop recording' : 'Start recording';

    return Scaffold(
      appBar: AppBar(title: const Text('New voice note')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isRecording ? Icons.mic : Icons.mic_none,
              size: 80,
              color: _isRecording ? Colors.red : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(_isRecording ? 'Recording...' : 'Press button to record'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _toggleRecording,
              child: Text(text),
            ),
            if (_currentPath != null && !_isRecording) ...[
              const SizedBox(height: 16),
              Text(
                'Saved to:\n$_currentPath',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
