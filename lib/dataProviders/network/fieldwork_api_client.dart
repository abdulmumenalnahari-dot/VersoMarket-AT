import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'data_source_url.dart';

/// A dedicated HTTP client for the Fieldwork API.
/// All Fieldwork endpoints are `application/json` only.
class FieldworkApiClient {
  final http.Client client;

  FieldworkApiClient({required this.client});

  // ─── GET ────────────────────────────────────────────────────────────────────

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('${DataSourceURL.fieldworkBaseUrl}$path');
    log('[Fieldwork GET] $uri');
    final response = await client.get(uri, headers: _headers());
    return _handleResponse(response);
  }

  // ─── POST ───────────────────────────────────────────────────────────────────

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${DataSourceURL.fieldworkBaseUrl}$path');
    log('[Fieldwork POST] $uri  body: $body');
    final response = await client.post(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ─── PUT ────────────────────────────────────────────────────────────────────

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${DataSourceURL.fieldworkBaseUrl}$path');
    log('[Fieldwork PUT] $uri  body: $body');
    final response = await client.put(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  dynamic _handleResponse(http.Response response) {
    log('[Fieldwork] status=${response.statusCode}  body=${response.body}');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    // 404 = endpoint not yet deployed on server → return null gracefully
    if (response.statusCode == 404) {
      log('[Fieldwork] 404 – endpoint not ready yet, returning null');
      return null;
    }
    throw Exception(
        'Fieldwork API error ${response.statusCode}: ${response.body}');
  }
}
