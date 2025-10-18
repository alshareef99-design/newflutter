import 'dart:developer' as developer;

import 'package:file_picker/file_picker.dart';
import 'package:lsc/Helper/api_helper.dart';
import 'package:lsc/Models/available_slots.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:http_parser/http_parser.dart';

import 'package:http/http.dart' as http;
import '../Models/service_category_files.dart';

class ServicesApis {
  static Future<List<Requests>> getTransactions(
      {Map<String, dynamic>? searchKeys}) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.get_transactions.get_transactions",
      body: searchKeys ?? {},
    );
    
    developer.log(
      '=============== GET TRANSACTIONS RESPONSE ===============',
      name: 'SERVICES_API',
    );
    developer.log(
      'Response Keys: ${responseMessage.keys.toList()}',
      name: 'SERVICES_API',
    );
    developer.log(
      'Status: ${responseMessage["status"]}',
      name: 'SERVICES_API',
    );
    developer.log(
      'Has requests: ${responseMessage.containsKey("requests")}',
      name: 'SERVICES_API',
    );
    developer.log(
      '========================================================',
      name: 'SERVICES_API',
    );
    
    // Check status field instead of success
    if (responseMessage["status"] == "success") {
      print('responseMessage["requests"] ${responseMessage["requests"]}');
      return (responseMessage["requests"] as List)
          .map((item) => Requests.fromJson(item))
          .toList();
    } else {
      throw ApiException(
          responseMessage["message"] ?? 'Failed to get transactions');
    }
  }

  static Future<dynamic> createComment(String requestId, String content,
      {PlatformFile? file}) async {
    var files = <http.MultipartFile>[];
    if (file != null) {
      // Use fromBytes for web compatibility (works on all platforms)
      files.add(
        http.MultipartFile.fromBytes(
          'files', // Assuming the API expects the file under the key 'files'
          file.bytes!,
          filename: file.name,
          contentType: getContentType(file.extension!),
        ),
      );
    }

    final responseMessage = await ApiHelper.multipart(
      "/lsc_api.lsc_api.comment_with_file.create_attached_comment",
      fields: {
        "client_transaction": requestId,
        "comment_content": content,
      },
      files: files,
    );

    // The backend may respond in two shapes:
    // 1) { "status": "success", "message": "..." }
    // 2) { "message": { "success": true, "comment": {..} } }

    final bool isSuccess =
        (responseMessage["status"] == "success") || // shape 1
            (responseMessage["success"] ==
                true); // shape 2 – already unwrapped by ApiHelper

    if (isSuccess) {
      return responseMessage["message"];
    }

    // Extract a sensible error message if provided
    dynamic errMsg = responseMessage["message"];
    if (errMsg is Map && errMsg["message"] != null) {
      errMsg = errMsg["message"];
    }
    throw ApiException(errMsg ?? 'Failed to create comment');
  }

  static Future<List<ServiceCategory>> getCategories({String? parent}) async {
    final items = await ApiHelper.get(
      "/lsc_api.lsc_api.get_service_cats.get_categories",
      queryParams: parent != null ? {'parent': parent} : null,
    );
    return (items as List)
        .map((item) => ServiceCategory.fromJson(item))
        .toList();
  }

  static Future<List<AvailableSlots>> getAvailableDates(
      String date, String item) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.doctype.employee_appointment.employee_appointment.get_availability_data",
      body: {
        "date": date,
        "item": item,
      },
    );

    // This endpoint has unique success/error structure
    List<dynamic> responseDetails = responseMessage["slot_details"];
    List<dynamic> responseavailSlot = responseDetails.first["avail_slot"];
    return responseavailSlot
        .map((ele) => AvailableSlots.fromJson(ele))
        .toList();
  }

  static Future<String> createTransaction(
    Map<String, String> fields,
    List<ServiceCategoryFiles> filesData,
  ) async {
    List<http.MultipartFile> files = [];
    for (var fileData in filesData) {
      if (fileData.file != null) {
        // Use fromBytes for web compatibility
        files.add(
          http.MultipartFile.fromBytes(
            fileData.fileName,
            fileData.file!.bytes!,
            filename: fileData.file!.name,
            contentType: getContentType(fileData.file!.extension!),
          ),
        );
      }
    }

    final responseMessage = await ApiHelper.multipart(
      "/lsc_api.lsc_api.upsert_transaction.create_transaction",
      fields: fields,
      files: files,
    );

    if (responseMessage["status"] == "success") {
      return responseMessage["message"];
    }

    // API returned an error status – surface its message if available.
    final errorMsg = responseMessage["message"] ??
        responseMessage["Error"] ??
        'Failed to create transaction';
    throw ApiException(errorMsg);
  }

  static MediaType? getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'pdf':
        return MediaType('application', 'pdf');
      case 'doc':
        return MediaType('application', 'msword');
      case 'docx':
        return MediaType('application',
            'vnd.openxmlformats-officedocument.wordprocessingml.document');
      default:
        return null; // Or a generic 'application/octet-stream'
    }
  }

  static Future<List<RequestComment>> getTransactionComments(
      String transactionName) async {
    const String endpoint =
        "/lsc_api.lsc_api.get_transactions.get_transaction_comments";
    try {
      final Map<String, dynamic> response = await ApiHelper.post(
        endpoint,
        body: {'transaction_name': transactionName},
      );

      developer.log(
        '=============== GET COMMENTS RESPONSE ===============',
        name: 'SERVICES_API',
      );
      developer.log(
        'Response Keys: ${response.keys.toList()}',
        name: 'SERVICES_API',
      );
      developer.log(
        'Status: ${response["status"]}',
        name: 'SERVICES_API',
      );
      developer.log(
        'Success: ${response["success"]}',
        name: 'SERVICES_API',
      );
      developer.log(
        'Has comments: ${response.containsKey("comments")}',
        name: 'SERVICES_API',
      );
      developer.log(
        '====================================================',
        name: 'SERVICES_API',
      );

      // Check for success - support both status field and success boolean
      // Some endpoints return status: "success", others return success: true
      bool isSuccessful = (response["status"] == "success") || (response["success"] == true);
      
      if (isSuccessful && response['comments'] != null) {
        final List<dynamic> commentsJson = response['comments'];
        return commentsJson
            .map((json) => RequestComment.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load comments: status=${response["status"]}, success=${response["success"]}, has_comments=${response.containsKey("comments")}');
      }
    } catch (e) {
      print("Error fetching transaction comments: $e");
      rethrow;
    }
  }

  static Future<RequestComment> addComment(
      String transactionName, String content) async {
    const String endpoint =
        "/lsc_api.lsc_api.comment_with_file.create_attached_comment";
    try {
      // The API expects FormData, so we use the multipart helper.
      final Map<String, dynamic> response = await ApiHelper.multipart(
        endpoint,
        fields: {
          'client_transaction': transactionName,
          'comment_content': content,
        },
        files: [], // No files for now
      );

      // Check for success - support both status field and success boolean
      bool isSuccessful = (response["status"] == "success") || (response["success"] == true);
      
      if (isSuccessful && response['comment'] != null) {
        return RequestComment.fromJson(response['comment']);
      } else {
        throw Exception('Failed to post comment: status=${response["status"]}, success=${response["success"]}');
      }
    } catch (e) {
      print("Error posting comment: $e");
      rethrow;
    }
  }

  static Future<void> reopenTransaction(String transactionName) async {
    const String endpoint =
        "/lsc_api.lsc_api.upsert_transaction.reopen_transaction";
    try {
      await ApiHelper.post(
        endpoint,
        body: {'transaction_name': transactionName},
      );
    } catch (e) {
      print("Error reopening transaction: $e");
      rethrow;
    }
  }

  static Future<void> rateTransaction(
      String transactionName, int rating, String comment) async {
    const String endpoint =
        "/lsc_api.lsc_api.upsert_transaction.rate_transaction";
    try {
      await ApiHelper.post(
        endpoint,
        body: {
          'transaction_name': transactionName,
          'rating': rating.toString(),
          'comment': comment,
        },
      );
    } catch (e) {
      print("Error rating transaction: $e");
      rethrow;
    }
  }

  /// Create FCM token for push notifications
  /// 
  /// Backend endpoint: POST /api/method/lsc_api.lsc_api.notification_token.create_notification_token
  /// Required params: token, user, device_type
  static Future<Map<String, dynamic>> createFCMToken({
    required String token,
    required String user,
    required String deviceType,
  }) async {
    developer.log('📤 Creating FCM token', name: 'ServicesApis');
    developer.log('   User: $user, Device: $deviceType', name: 'ServicesApis');
    
    try {
      final response = await ApiHelper.post(
        '/lsc_api.lsc_api.notification_token.create_notification_token',
        {
          'token': token,
          'user': user,
          'device_type': deviceType,
        },
      );
      
      developer.log('✅ FCM token created successfully', name: 'ServicesApis');
      return response;
    } catch (e) {
      developer.log('❌ Failed to create FCM token: $e', 
        name: 'ServicesApis', 
        error: e
      );
      rethrow;
    }
  }
}
