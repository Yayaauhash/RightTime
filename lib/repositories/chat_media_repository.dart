import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'auth_repository.dart';

class ChatMediaRepository {
  ChatMediaRepository({
    required AuthRepository authRepository,
    required String supabaseUrl,
    required String publishableKey,
    http.Client? client,
  })  : _authRepository = authRepository,
        _publishableKey = publishableKey,
        _client = client ?? http.Client(),
        _endpoint = Uri.parse(
          '${supabaseUrl.replaceFirst(RegExp(r'/+$'), '')}/functions/v1/chat-media',
        );

  static const maxFileSizeBytes = 3 * 1024 * 1024;

  final AuthRepository _authRepository;
  final String _publishableKey;
  final http.Client _client;
  final Uri _endpoint;

  Future<String> uploadChatMedia({
    required String conversationId,
    required String type,
    required Uint8List bytes,
  }) async {
    if (type != 'image' && type != 'audio') {
      throw ArgumentError.value(type, 'type');
    }
    if (conversationId.isEmpty || bytes.isEmpty) {
      throw ArgumentError('Conversation and media data are required.');
    }
    if (bytes.length > maxFileSizeBytes) {
      throw ArgumentError('Media exceeds the 3 MB limit.');
    }

    final response = await _post({
      'action': 'upload',
      'conversationId': conversationId,
      'type': type,
      'data': base64Encode(bytes),
    });
    final path = response['path'];
    if (path is! String || path.isEmpty) {
      throw const FormatException('Media upload returned no storage path.');
    }
    return path;
  }

  Future<Uri> createSignedUrl({
    required String conversationId,
    required String path,
  }) async {
    if (!path.startsWith('$conversationId/')) {
      throw ArgumentError.value(path, 'path');
    }
    final response = await _post({
      'action': 'signedUrl',
      'conversationId': conversationId,
      'path': path,
    });
    final url = response['signedUrl'];
    if (url is! String) {
      throw const FormatException('Media response returned no signed URL.');
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const FormatException('Media response returned an invalid URL.');
    }
    return uri;
  }

  Future<void> deleteUploadedMedia({
    required String conversationId,
    required String path,
  }) async {
    await _post({
      'action': 'delete',
      'conversationId': conversationId,
      'path': path,
    });
  }

  Future<Map<String, dynamic>> _post(Map<String, Object> body) async {
    final token = await _authRepository.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in to send or view chat media.');
    }
    final response = await _client.post(
      _endpoint,
      headers: {
        'apikey': _publishableKey,
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
          'Media service returned an invalid response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = decoded['error'];
      throw StateError(
        error is String
            ? error
            : 'Media request failed (${response.statusCode}).',
      );
    }
    return decoded;
  }
}
