import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:lsc/Helper/utilities.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiHelper {
  static Future<Map<String, String>> _getHeaders({bool withAuth = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'accept-language': prefs.getString('language') ?? 'en',
    };
    if (withAuth) {
      final token = prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      // // Attach session cookie if we have one – some endpoints rely on it.
      // final sid = prefs.getString('session_id');
      // if (sid != null && sid.isNotEmpty) {
      //   headers['Cookie'] = 'sid=$sid';
      // }
    }
    return headers;
  }

  static Future<dynamic> _handleResponse(http.Response response) async {
    developer.log(
      '----------------- API RESPONSE -----------------',
      name: 'API_HELPER',
    );
    developer.log(
      'URI: ${response.request?.method} ${response.request?.url}',
      name: 'API_HELPER',
    );
    developer.log(
      'STATUS CODE: ${response.statusCode}',
      name: 'API_HELPER',
    );
    developer.log(
      'HEADERS: ${jsonEncode(response.headers)}',
      name: 'API_HELPER',
    );
    developer.log(
      'RESPONSE BODY: ${jsonDecode(response.body)}',
      name: 'API_HELPER',
    );
    developer.log(
      '------------------------------------------------',
      name: 'API_HELPER',
    );

    final dynamic decodedResponse = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Persist session cookie if present
      if (response.request?.url
                  .toString()
                  .endsWith('/lsc_api.lsc_api.login.login') ==
              true &&
          response.request?.method == 'POST' &&
          response.headers.containsKey('set-cookie')) {
        final setCookie = response.headers['set-cookie'];
        if (setCookie != null) {
          final sidMatch = RegExp(r'sid=([^;]+)').firstMatch(setCookie);
          if (sidMatch != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('session_id', sidMatch.group(1)!);
          }
        }
      }
      if (decodedResponse['message'] != null) {
        // Many API calls wrap the actual data inside a 'message' key.
        return decodedResponse['message'];
      }

      // Some calls might return the data directly.
      return decodedResponse;
    } else {
      // Try to find a meaningful error message in the response.
      if (decodedResponse != null && decodedResponse['message'] != null) {
        throw ApiException(decodedResponse['message'].toString());
      }

      // Some endpoints return validation errors inside `_server_messages`
      if (decodedResponse != null &&
          decodedResponse['_server_messages'] != null) {
        final rawServer = decodedResponse['_server_messages'];
        try {
          final List<dynamic> serverMsgs = rawServer is String
              ? jsonDecode(rawServer)
              : (rawServer as List<dynamic>);

          if (serverMsgs.isNotEmpty) {
            final dynamic firstRaw = serverMsgs.first;

            // If it's a JSON string, decode it once more
            final dynamic firstObj =
                firstRaw is String ? jsonDecode(firstRaw) : firstRaw;

            if (firstObj is Map && firstObj['message'] != null) {
              throw ApiException(firstObj['message'].toString());
            }
          }
        } catch (e) {
          // If any parsing fails, continue to generic handling
        }
      }
      if (decodedResponse != null && decodedResponse['exception'] != null) {
        throw ApiException(decodedResponse['exception'].toString());
      }
      if (decodedResponse != null && decodedResponse['Error'] != null) {
        throw ApiException(decodedResponse['Error'].toString());
      }
      throw ApiException(
          'An unknown error occurred. Status code: ${response.statusCode}');
    }
  }

  static Future<dynamic> get(
    String endpoint, {
    bool withAuth = true,
    Map<String, String>? queryParams,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final url = urlHttpProviderQuery(endpoint, queryParams: queryParams);
      final headers = await _getHeaders(withAuth: withAuth);
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        headers.addAll(extraHeaders);
      }

      developer.log(
        '----------------- API REQUEST ------------------',
        name: 'API_HELPER',
      );
      developer.log('METHOD: GET', name: 'API_HELPER');
      developer.log('URI: $url', name: 'API_HELPER');
      developer.log('HEADERS: ${jsonEncode(headers)}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      final response = await http.get(url, headers: headers);
      return _handleResponse(response);
    } catch (e) {
      // Re-throw our custom exception or wrap a new one.
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute GET request: $e');
    }
  }

  static Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
    bool withAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final url = urlHttpProvider(endpoint);
      final headers = await _getHeaders(withAuth: withAuth);
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        headers.addAll(extraHeaders);
      }

      developer.log(
        '----------------- API REQUEST ------------------',
        name: 'API_HELPER',
      );
      developer.log('METHOD: POST', name: 'API_HELPER');
      developer.log('URI: $url', name: 'API_HELPER');
      developer.log('HEADERS: ${jsonEncode(headers)}', name: 'API_HELPER');
      developer.log('BODY: ${jsonEncode(body)}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      final response =
          await http.post(url, headers: headers, body: jsonEncode(body));
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute POST request: $e');
    }
  }

  static Future<dynamic> multipart(
    String endpoint, {
    required Map<String, String> fields,
    required List<http.MultipartFile> files,
    bool withAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final url = urlHttpProvider(endpoint);
      final headers = await _getHeaders(withAuth: withAuth);
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        headers.addAll(extraHeaders);
      }

      // For multipart, the http package sets its own content-type with boundary.
      // So we remove our 'Content-Type' header.
      headers.remove('Content-Type');

      final request = http.MultipartRequest('POST', url)
        ..headers.addAll(headers)
        ..fields.addAll(fields)
        ..files.addAll(files);

      developer.log(
        '----------------- API REQUEST ------------------',
        name: 'API_HELPER',
      );
      developer.log('METHOD: MULTIPART POST', name: 'API_HELPER');
      developer.log('URI: $url', name: 'API_HELPER');
      developer.log('HEADERS: ${jsonEncode(headers)}', name: 'API_HELPER');
      developer.log('FIELDS: ${jsonEncode(fields)}', name: 'API_HELPER');
      developer.log(
        'FILES: ${files.map((f) => f.filename).join(', ')}',
        name: 'API_HELPER',
      );
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute multipart request: $e');
    }
  }
}
