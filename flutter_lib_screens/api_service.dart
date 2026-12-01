import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Émulateur Android : 10.0.2.2 = votre PC.
/// Vrai téléphone : mettez l'IP du PC, ex : http://192.168.1.20:8080/api
const String baseUrl = 'http://10.0.2.2:8080/api';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  static const _headers = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 15);

  static dynamic _decode(http.Response r) {
    dynamic body;
    try {
      body = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {}
    if (r.statusCode != 200) {
      throw ApiException(body is Map && body['error'] != null
          ? '${body['error']}'
          : 'Erreur serveur (${r.statusCode})');
    }
    return body;
  }

  static Future<dynamic> _run(Future<http.Response> Function() call) async {
    try {
      return _decode(await call().timeout(_timeout));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          "Impossible de joindre le serveur. Vérifiez qu'il est démarré.");
    }
  }

  // ---------- Comptes ----------
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final r = await _run(() => http.post(Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode({'name': name, 'email': email, 'password': password})));
    return Map<String, dynamic>.from(r);
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _run(() => http.post(Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password})));
    return Map<String, dynamic>.from(r);
  }

  // ---------- Annonces ----------
  static Future<List<dynamic>> getPosts() async {
    final r = await _run(() => http.get(Uri.parse('$baseUrl/posts')));
    return r as List<dynamic>;
  }

  static Future<void> createPost({
    required int authorId,
    required String type, // 'LOST' ou 'FOUND'
    required String title,
    required String category,
    required String date,
    required String location,
    required String description,
    required String contact,
    Uint8List? imageBytes,
  }) async {
    await _run(() => http.post(Uri.parse('$baseUrl/posts'),
        headers: _headers,
        body: jsonEncode({
          'authorId': authorId,
          'type': type,
          'title': title,
          'category': category,
          'date': date,
          'location': location,
          'description': description,
          'contact': contact,
          'image': imageBytes == null ? null : base64Encode(imageBytes),
        })));
  }

  static Future<void> deletePost(int postId, int userId) async {
    await _run(() =>
        http.delete(Uri.parse('$baseUrl/posts/$postId?userId=$userId')));
  }

  // ---------- Messages ----------
  static Future<void> sendMessage({
    required int postId,
    required int senderId,
    required int receiverId,
    required String content,
  }) async {
    await _run(() => http.post(Uri.parse('$baseUrl/messages'),
        headers: _headers,
        body: jsonEncode({
          'postId': postId,
          'senderId': senderId,
          'receiverId': receiverId,
          'content': content,
        })));
  }

  static Future<List<dynamic>> getMessages(int userId) async {
    final r = await _run(() => http.get(Uri.parse('$baseUrl/messages/user/$userId')));
    return r as List<dynamic>;
  }
}
