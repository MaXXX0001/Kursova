import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioRecorderService {
  final AudioRecorder _record = AudioRecorder();

  Future<String?> startRecording(int userId) async {
    final hasPermission = await _record.hasPermission();
    if (!hasPermission) return null;

    final dir = await getApplicationDocumentsDirectory();
    final userDir = Directory('${dir.path}/user_$userId');
    if (!await userDir.exists()) {
      await userDir.create(recursive: true);
    }

    final path =
        '${userDir.path}/note_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _record.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );

    return path;
  }

  Future<String?> stopRecording() async {
    if (!await _record.isRecording()) return null;
    return await _record.stop();
  }

  Future<void> dispose() async {
    await _record.dispose();
  }
}
