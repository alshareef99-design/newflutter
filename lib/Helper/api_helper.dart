import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:lsc/Helper/utilities.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Custom exception for API errors with enhanced error details
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, dynamic>? details;

  ApiException(
    this.message, {
    this.statusCode,
    this.errorCode,
    this.details,
  });

  @override
  String toString() {
    if (errorCode != null) {
      return '$errorCode: $message';
    }
    return message;
  }
}

/// Standardized API response structure matching backend format
class ApiResponse {
  final bool success;
  final String status;
  final String? message;
  final dynamic data;
  final String? errorCode;
  final Map<String, dynamic>? details;
  final Map<String, dynamic>? pagination;
  final Map<String, dynamic>? raw; // Keep raw response for backward compatibility

  ApiResponse({
    required this.success,
    required this.status,
    this.message,
    this.data,
    this.errorCode,
    this.details,
    this.pagination,
    this.raw,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      status: json['status'] ?? (json['success'] == true ? 'success' : 'error'),
      message: json['message'],
      data: json['data'],
      errorCode: json['error_code'],
      details: json['details'],
      pagination: json['pagination'],
      raw: json,
    );
  }

  /// Check if response has paginated data
  bool get isPaginated => pagination != null;

  /// Get current page number
  int get currentPage => pagination?['page'] ?? 1;

  /// Get page size
  int get pageSize => pagination?['page_size'] ?? 20;

  /// Get total count
  int get totalCount => pagination?['total_count'] ?? 0;

  /// Check if there's a next page
  bool get hasNext => pagination?['has_next'] ?? false;

  /// Check if there's a previous page
  bool get hasPrev => pagination?['has_prev'] ?? false;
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
    }
    return headers;
  }

  /// Parse and handle the standardized API response
  static ApiResponse _parseResponse(http.Response response) {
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
      'RESPONSE BODY: ${response.body}',
      name: 'API_HELPER',
    );
    developer.log(
      '------------------------------------------------',
      name: 'API_HELPER',
    );

    try {
      final Map<String, dynamic> decodedResponse = jsonDecode(response.body);
      
      // Handle Frappe's nested "message" wrapper format
      Map<String, dynamic> actualResponse = decodedResponse;
      if (decodedResponse.containsKey('message') && 
          decodedResponse['message'] is Map<String, dynamic>) {
        actualResponse = decodedResponse['message'] as Map<String, dynamic>;
        
        // Preserve any top-level fields that should be included
        // (e.g., home_page, full_name, etc.)
        decodedResponse.forEach((key, value) {
          if (key != 'message' && !actualResponse.containsKey(key)) {
            actualResponse[key] = value;
          }
        });
      }
      
      // Create ApiResponse from the standardized backend format
      final apiResponse = ApiResponse.fromJson(actualResponse);
      
      // Persist session cookie if present (for login endpoints)
      if (response.request?.url
                  .toString()
                  .contains('login') ==
              true &&
          response.request?.method == 'POST' &&
          response.headers.containsKey('set-cookie')) {
        _persistSessionCookie(response.headers['set-cookie']!);
      }
      
      return apiResponse;
    } catch (e) {
      developer.log(
        'ERROR parsing response: $e',
        name: 'API_HELPER',
        error: e,
      );
      throw ApiException(
        'Failed to parse response',
        statusCode: response.statusCode,
      );
    }
  }

  /// Persist session cookie from response headers
  static Future<void> _persistSessionCookie(String setCookie) async {
    final sidMatch = RegExp(r'sid=([^;]+)').firstMatch(setCookie);
    if (sidMatch != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('session_id', sidMatch.group(1)!);
    }
  }

  /// Handle API response and throw exception if not successful
  static dynamic _handleResponse(http.Response response) async {
    final apiResponse = _parseResponse(response);

    developer.log(
      '----------------- HANDLE RESPONSE -----------------',
      name: 'API_HELPER',
    );
    developer.log(
      'SUCCESS: ${apiResponse.success}',
      name: 'API_HELPER',
    );
    developer.log(
      'STATUS: ${apiResponse.status}',
      name: 'API_HELPER',
    );
    developer.log(
      'DATA TYPE: ${apiResponse.data?.runtimeType}',
      name: 'API_HELPER',
    );
    developer.log(
      'DATA: ${jsonEncode(apiResponse.data)}',
      name: 'API_HELPER',
    );

    // Check if the response indicates success
    if (apiResponse.success) {
      // For backward compatibility, return the data directly if available
      // If data is a Map, merge it with other top-level fields from raw response
      if (apiResponse.data != null) {
        if (apiResponse.data is Map<String, dynamic>) {
          // Create a copy of the data
          final Map<String, dynamic> result = Map<String, dynamic>.from(apiResponse.data);
          
          // Add success, status and message at top level for backward compatibility
          result['success'] = apiResponse.success;
          result['status'] = apiResponse.status;
          if (apiResponse.message != null) {
            result['message'] = apiResponse.message;
          }
          
          // Merge any other top-level fields that aren't in data
          if (apiResponse.raw != null) {
            apiResponse.raw!.forEach((key, value) {
              // Don't overwrite data fields, but add extra top-level fields
              if (!result.containsKey(key) && 
                  key != 'data' && 
                  key != 'error_code' && 
                  key != 'details' && 
                  key != 'pagination') {
                result[key] = value;
              }
            });
          }
          
          developer.log(
            'FINAL RESULT: ${jsonEncode(result)}',
            name: 'API_HELPER',
          );
          developer.log(
            'RESULT KEYS: ${result.keys.toList()}',
            name: 'API_HELPER',
          );
          developer.log(
            '---------------------------------------------------',
            name: 'API_HELPER',
          );
          
          return result;
        }
        // If data is not a Map, return it directly
        return apiResponse.data;
      }
      
      // Return raw response for legacy endpoints that don't follow new format
      return apiResponse.raw;
    } else {
      // Response indicates failure - throw ApiException with details
      throw ApiException(
        apiResponse.message ?? 'Operation failed',
        statusCode: response.statusCode,
        errorCode: apiResponse.errorCode,
        details: apiResponse.details,
      );
    }
  }

  /// Get full ApiResponse object (useful for paginated responses)
  static Future<ApiResponse> getResponse(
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
      return _parseResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute GET request: $e');
    }
  }

  /// Post request returning full ApiResponse object
  static Future<ApiResponse> postResponse(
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
      return _parseResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute POST request: $e');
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

  /// Make a GET request to an external/absolute URI (not using urlHttpProvider)
  /// This is useful for direct Frappe API calls or other external services
  static Future<dynamic> getExternal(
    Uri uri, {
    bool withAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final headers = await _getHeaders(withAuth: withAuth);
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        headers.addAll(extraHeaders);
      }

      developer.log(
        '----------------- EXTERNAL API REQUEST ---------',
        name: 'API_HELPER',
      );
      developer.log('METHOD: GET', name: 'API_HELPER');
      developer.log('URI: $uri', name: 'API_HELPER');
      developer.log('HEADERS: ${jsonEncode(headers)}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      final response = await http.get(uri, headers: headers);
      
      developer.log(
        '----------------- EXTERNAL API RESPONSE --------',
        name: 'API_HELPER',
      );
      developer.log('STATUS CODE: ${response.statusCode}', name: 'API_HELPER');
      developer.log('RESPONSE BODY: ${response.body}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      // For external APIs, just decode and return the response
      // Don't use _handleResponse since external APIs may not follow our format
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        final decoded = jsonDecode(response.body);
        throw ApiException(
          decoded['message'] ?? decoded['error'] ?? 'External API request failed',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute external GET request: $e');
    }
  }

  /// Make a POST request to an external/absolute URI (not using urlHttpProvider)
  /// This is useful for direct Frappe API calls or other external services
  static Future<dynamic> postExternal(
    Uri uri, {
    required Map<String, dynamic> body,
    bool withAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final headers = await _getHeaders(withAuth: withAuth);
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        headers.addAll(extraHeaders);
      }

      developer.log(
        '----------------- EXTERNAL API REQUEST ---------',
        name: 'API_HELPER',
      );
      developer.log('METHOD: POST', name: 'API_HELPER');
      developer.log('URI: $uri', name: 'API_HELPER');
      developer.log('HEADERS: ${jsonEncode(headers)}', name: 'API_HELPER');
      developer.log('BODY: ${jsonEncode(body)}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      final response =
          await http.post(uri, headers: headers, body: jsonEncode(body));
      
      developer.log(
        '----------------- EXTERNAL API RESPONSE --------',
        name: 'API_HELPER',
      );
      developer.log('STATUS CODE: ${response.statusCode}', name: 'API_HELPER');
      developer.log('RESPONSE BODY: ${response.body}', name: 'API_HELPER');
      developer.log(
        '------------------------------------------------',
        name: 'API_HELPER',
      );

      // For external APIs, just decode and return the response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        final decoded = jsonDecode(response.body);
        throw ApiException(
          decoded['message'] ?? decoded['error'] ?? 'External API request failed',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to execute external POST request: $e');
    }
  }
}
