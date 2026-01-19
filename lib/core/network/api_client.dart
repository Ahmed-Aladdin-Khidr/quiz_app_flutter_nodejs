import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class ApiClient {
  final String baseUrl;
  final Map<String, String> defaultHeaders;

  ApiClient({
    String? baseUrl,
    Map<String, String>? defaultHeaders,
  })  : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        defaultHeaders = defaultHeaders ?? {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        };

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      Uri uri = Uri.parse('$baseUrl$endpoint');
      
      if (queryParameters != null && queryParameters.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParameters.map(
          (key, value) => MapEntry(key, value.toString()),
        ));
      }

      final response = await http.get(
        uri,
        headers: {...defaultHeaders, ...?headers},
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {...defaultHeaders, ...?headers},
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    // Check if response is HTML (ngrok error page, etc.)
    if (response.body.trim().startsWith('<!DOCTYPE') || 
        response.body.trim().startsWith('<html')) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Server returned HTML instead of JSON. This may be a proxy/gateway error.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      try {
        return jsonDecode(response.body);
      } catch (e) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Invalid JSON response: ${e.toString()}',
        );
      }
    } else {
      try {
        final errorBody = response.body.isNotEmpty
            ? jsonDecode(response.body) as Map<String, dynamic>
            : {};
        throw ApiException(
          statusCode: response.statusCode,
          message: errorBody['error'] ?? 'Request failed',
        );
      } catch (e) {
        // If JSON parsing fails, check if it's HTML
        if (response.body.trim().startsWith('<!DOCTYPE') || 
            response.body.trim().startsWith('<html')) {
          throw ApiException(
            statusCode: response.statusCode,
            message: 'Server returned HTML error page. Gateway or proxy error.',
          );
        }
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Request failed with status ${response.statusCode}',
        );
      }
    }
  }

  Future<List<dynamic>> getList(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      Uri uri = Uri.parse('$baseUrl$endpoint');
      
      if (queryParameters != null && queryParameters.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParameters.map(
          (key, value) => MapEntry(key, value.toString()),
        ));
      }

      final response = await http.get(
        uri,
        headers: {...defaultHeaders, ...?headers},
      );

      // Check if response is HTML (ngrok error page, etc.)
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html')) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Server returned HTML instead of JSON. This may be a proxy/gateway error.',
        );
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return [];
        }
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is List) {
            return decoded;
          }
          return [];
        } catch (e) {
          throw ApiException(
            statusCode: response.statusCode,
            message: 'Invalid JSON response: ${e.toString()}',
          );
        }
      } else {
        try {
          final errorBody = response.body.isNotEmpty
              ? jsonDecode(response.body) as Map<String, dynamic>
              : {};
          throw ApiException(
            statusCode: response.statusCode,
            message: errorBody['error'] ?? 'Request failed',
          );
        } catch (e) {
          // If JSON parsing fails, check if it's HTML
          if (response.body.trim().startsWith('<!DOCTYPE') || 
              response.body.trim().startsWith('<html')) {
            throw ApiException(
              statusCode: response.statusCode,
              message: 'Server returned HTML error page. Gateway or proxy error.',
            );
          }
          throw ApiException(
            statusCode: response.statusCode,
            message: 'Request failed with status ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
