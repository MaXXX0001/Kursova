import 'package:flutter/material.dart';
import '../data/note_repository.dart';
import '../services/audio_player_service.dart';
import '../services/transcription_service.dart';

class NoteDetailScreen extends StatefulWidget {
  final Map<String, Object?> note;
  final int userId;

  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.userId,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final AudioPlayerService _playerService = AudioPlayerService();
  final NoteRepository _noteRepo = NoteRepository();
  late String _filePath;
  late String _createdAt;
  late String _transcript;
  late int _id;

  bool _isTranscribing = false;

  @override
  void initState() {
    super.initState();
    _filePath = widget.note['file_path'] as String;
    _createdAt = widget.note['created_at'] as String;
    _transcript = (widget.note['transcript'] as String?) ?? '';
    _id = widget.note['id'] as int;
  }

  @override
  void dispose() {
    _playerService.dispose();
    super.dispose();
  }

  Future<void> _transcribe() async {
    setState(() {
      _isTranscribing = true;
    });

    try {
      final service = TranscriptionService(
        apiKey: '8daab5705bf640438f9e06f0d7403736',
      );

      final text = await service.transcribeFile(_filePath);

      await _noteRepo.updateTranscript(id: _id, transcript: text);

      if (!mounted) return;
      setState(() {
        _transcript = text;
        _isTranscribing = false;
      });

      service.dispose();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTranscribing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transcription error: $e')),
      );
    }
  }


  Future<void> _togglePlay() async {
    try {
      if (_playerService.isPlaying) {
        await _playerService.pause();
      } else {
        await _playerService.play(_filePath);
      }
      setState(() {});
    } catch (e) {
      debugPrint('Play error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Play error: $e')),
        );
      }
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Note details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Created: $_createdAt',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Transcript:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _transcript.isEmpty ? '(no transcript yet)' : _transcript,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),

            Center(
              child: _isTranscribing
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                onPressed: _transcript.isEmpty ? _transcribe : null,
                icon: const Icon(Icons.text_snippet),
                label: const Text('Transcribe'),
              ),
            ),

            const SizedBox(height: 24),

            Center(
              child: StreamBuilder<bool>(
                stream: _playerService.player.playingStream,
                initialData: false,
                builder: (context, snapshot) {
                  final isPlaying = snapshot.data ?? false;
                  return ElevatedButton.icon(
                    onPressed: _togglePlay,
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                    label: Text(isPlaying ? 'Pause' : 'Play'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
