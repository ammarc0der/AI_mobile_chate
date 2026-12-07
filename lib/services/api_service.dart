import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/chat_reply.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const _unreachable =
      "Can't reach the server. Make sure the API is running and the address is correct.";

  Future<List<String>> getSuggestions(String query) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/suggest')
          .replace(queryParameters: {'q': query});

      final response = await http.get(uri).timeout(AppConfig.requestTimeout);

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response from the server.');
      }

      if (response.statusCode != 200) {
        throw ApiException(
          decoded['error']?.toString() ??
              'Server error (${response.statusCode}).',
        );
      }

      final rawSuggestions = decoded['suggestions'] as List? ?? const [];

      return rawSuggestions
          .map((item) {
            if (item is Map) return item['question']?.toString() ?? '';
            return item.toString();
          })
          .where((question) => question.isNotEmpty)
          .toList();
    } on SocketException {
      throw const ApiException(_unreachable);
    } on http.ClientException {
      throw const ApiException(_unreachable);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } on TypeError {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  Future<ChatReply> sendMessage(String message) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConfig.baseUrl}/chat'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({'question': message}),
          )
          .timeout(AppConfig.requestTimeout);

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response from the server.');
      }

      if (response.statusCode == 200) {
        return ChatReply.fromJson(decoded);
      }

      throw ApiException(
        decoded['error']?.toString() ??
            'Server error (${response.statusCode}).',
      );
    } on SocketException {
      throw const ApiException(_unreachable);
    } on http.ClientException {
      throw const ApiException(_unreachable);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } on TypeError {
      throw const ApiException('Unexpected response from the server.');
    }
  }
}
