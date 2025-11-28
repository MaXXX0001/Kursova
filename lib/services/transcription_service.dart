import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class TranscriptionService {
  static const _baseUrl = 'https://api.assemblyai.com/v2';

  final String apiKey;
  final http.Client _client;

  TranscriptionService({
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<String> _uploadFile(String filePath) async {
    final uri = Uri.parse('$_baseUrl/upload');
    final file = File(filePath);
    final bytes = await file.readAsBytes();

    final response = await _client.post(
      uri,
      headers: {
        'Authorization': apiKey,
        'Content-Type': 'application/octet-stream',
      },
      body: bytes,
    );

    if (response.statusCode != 200) {
      throw Exception('Upload failed: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final uploadUrl = data['upload_url'] as String?;
    if (uploadUrl == null) {
      throw Exception('No upload_url in response');
    }
    return uploadUrl;
  }

  Future<String> _submitTranscript(String audioUrl) async {
    final uri = Uri.parse('$_baseUrl/transcript');

    final response = await _client.post(
      uri,
      headers: {
        'Authorization': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'audio_url': audioUrl,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Submit failed: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final id = data['id'] as String?;
    if (id == null) {
      throw Exception('No transcript id in response');
    }
    return id;
  }

  Future<String> _waitForTranscript(String id) async {
    final uri = Uri.parse('$_baseUrl/transcript/$id');

    while (true) {
      final response = await _client.get(
        uri,
        headers: {
          'Authorization': apiKey,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Status check failed: ${response.statusCode} ${response.body}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final status = data['status'] as String?;

      if (status == 'completed') {
        final text = data['text'] as String?;
        return text ?? '';
      } else if (status == 'error') {
        throw Exception('Transcription error: ${data['error']}');
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<String> transcribeFile(String filePath) async {
    final uploadUrl = await _uploadFile(filePath);
    final transcriptId = await _submitTranscript(uploadUrl);
    return _waitForTranscript(transcriptId);
  }

  void dispose() {
    _client.close();
  }
}
