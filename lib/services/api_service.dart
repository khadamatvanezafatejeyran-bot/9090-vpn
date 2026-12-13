import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/server_profile.dart';

class ApiService {
  ApiService({http.Client? client, Uri? baseUri})
      : _client = client ?? http.Client(),
        _baseUri = baseUri ??
            Uri.parse(
              const String.fromEnvironment(
                'API_BASE_URL',
                defaultValue: 'https://api.9090vpn.example',
              ),
            );

  final http.Client _client;
  final Uri _baseUri;

  Future<List<ServerProfile>> fetchServers() async {
    final response = await _client
        .get(_baseUri.resolve('/api/v1/servers'), headers: _headers)
        .timeout(const Duration(seconds: 12));
    _checkResponse(response);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) throw const FormatException('Invalid server list');
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid server entry');
      }
      return ServerProfile.fromJson(item);
    }).toList(growable: false);
  }

  Future<ServerProfile> fetchProfile(String id) async {
    final response = await _client
        .get(
          _baseUri.resolve(
            '/api/v1/servers/${Uri.encodeComponent(id)}/profile',
          ),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 12));
    _checkResponse(response);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid server profile');
    }
    return ServerProfile.fromJson(decoded, withConfig: true);
  }

  Map<String, String> get _headers => const {
        'Accept': 'application/json',
        'Cache-Control': 'no-store',
        'Pragma': 'no-cache',
      };

  void _checkResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    if (response.statusCode == 404) {
      throw const ApiException('این سرور دیگر در دسترس نیست.');
    }
    if (response.statusCode >= 500) {
      throw const ApiException('سرویس سرورها موقتاً در دسترس نیست.');
    }
    throw ApiException(
      'دریافت اطلاعات سرور ناموفق بود (${response.statusCode}).',
    );
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
