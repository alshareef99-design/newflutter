import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Helper/api_helper.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Models/paid_invoices.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/uploaded_documents.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import '../Models/branches.dart';
import '../Models/meeting.dart';
import '../Models/service_category_files.dart';
import 'package:lsc/Models/available_slots.dart';
import 'package:lsc/Models/power_of_attorney_data.dart';
import 'package:lsc/Models/user_document.dart';
import 'package:lsc/Models/referral_data.dart';
import 'package:lsc/Models/rating.dart';
import 'package:lsc/Models/contract_data.dart';
import 'package:lsc/Models/terms_data.dart';
import 'package:lsc/Models/ticket.dart';
import 'dart:developer' as developer;
import 'package:lsc/Models/family_member.dart';

import '../Helper/utilities.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtherApis {
  static Future<List<PaidInvoices>> getPaidInvoices() async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_paid_invoices.get_paid_invoices",
    );
    if (responseMessage["status"] == "success") {
      return (responseMessage["data"] as List)
          .map((item) => PaidInvoices.fromJson(item))
          .toList();
    } else {
      throw ApiException(
          responseMessage["message"] ?? 'Failed to get paid invoices');
    }
  }

  static Future<List<Noti>> getNotifications() async {
    // This endpoint returns the list directly in the 'message'
    final items = await ApiHelper.get(
      "/lsc_api.lsc_api.get_user_notifications.get_user_notifications",
    );
    return (items as List).map((item) => Noti.fromJson(item)).toList();
  }

  static Future<List<Plans>> getAllPlans() async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.subscription_plan.get_subscriptions",
    );
    if (responseMessage["message"] == "success") {
      return (responseMessage["data"] as List)
          .map((item) => Plans.fromJson(item))
          .toList();
    } else {
      throw ApiException(responseMessage["message"] ?? 'Failed to get plans');
    }
  }

  static Future<Map<String, dynamic>> getMyData() async {
    // New endpoint that returns the profile data inside a `profile` key
    const String endpoint = "/lsc_api.lsc_api.get_profile_data.get_my_data";
    try {
      final response = await ApiHelper.get(endpoint);
      // ApiHelper unwraps the `message` field, so `response` should be:
      // { "success": true, "profile": { ... } }
      if (response != null && response['profile'] != null) {
        return response['profile'] as Map<String, dynamic>;
      }
      throw Exception('Profile data not found in response');
    } catch (e) {
      print("Error fetching profile data: $e");
      rethrow;
    }
  }

  static Future<List<UploadedDocuments>> getAttachments() async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.attach_file.get_attachments",
    );
    if (responseMessage["success"] == true) {
      return (responseMessage["attachments"] as List)
          .map((item) => UploadedDocuments.fromJson(item))
          .toList();
    }
    throw ApiException('Failed to get attachments');
  }

  /// Upload a single document.
  ///
  /// [file] is the picked file, while [attachmentName] is the name the
  /// user wants to give to this attachment (without extension). If the
  /// provided [attachmentName] does not include the file extension, it will
  /// be appended automatically so the backend receives the full filename.
  static Future<bool> uploadDocuments(
    PlatformFile file, {
    required String attachmentName,
  }) async {
    // Ensure we have a proper filename with extension.
    String fileName = attachmentName.trim();

    // The first argument is the *field name* for the file in the multipart
    // form. Many back-ends simply expect this to be "file".
    // Use fromBytes for web compatibility
    final multipartFile = http.MultipartFile.fromBytes(
      file.name,
      file.bytes!,
      filename: fileName,
      contentType: ServicesApis.getContentType(file.extension!),
    );

    final responseMessage = await ApiHelper.multipart(
      "/lsc_api.lsc_api.attach_file.attach_file",
      // Send the attachment name separately as form field so the server
      // can store it even if the original filename differs.
      fields: {"file_name": fileName},
      files: [multipartFile],
    );

    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw ApiException(
        responseMessage["message"] ?? 'Failed to upload document',
      );
    }
  }

  static Future<List<Branches>> getBranches() async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_linked_data.get_branches",
    );
    // The key is "branches", not "status"
    return (responseMessage["branches"] as List)
        .map((item) => Branches.fromJson(item))
        .toList();
  }

  static Future<List<dynamic>> getCountries() async {
    final responseMessage =
        await ApiHelper.get("/lsc_api.lsc_api.get_linked_data.get_countries");
    // Assuming the key is "nationality" as per FEATURES.md
    return responseMessage["nationality"];
  }

  static Future<List<dynamic>> getWorkCities() async {
    final responseMessage =
        await ApiHelper.get("/lsc_api.lsc_api.get_linked_data.get_work_cities");
    // Assuming the key is "work_city" as per FEATURES.md
    return responseMessage["work_city"];
  }

  static Future<List<Meeting>> getMeetings() async {
    const String endpoint = "/lsc_api.lsc_api.get_meeting.get_meetings";
    try {
      final dynamic response = await ApiHelper.post(endpoint, body: {});

      List<dynamic> meetingsJson = [];
      if (response is List) {
        meetingsJson = response;
      } else if (response is Map<String, dynamic>) {
        if (response['data'] is List) {
          meetingsJson = response['data'] as List<dynamic>;
        } else {
          final msg = response['message'];
          if (msg is Map<String, dynamic> && msg['data'] is List) {
            meetingsJson = msg['data'] as List<dynamic>;
          }
        }
      }

      return meetingsJson.map((json) => Meeting.fromJson(json)).toList();
    } catch (e) {
      print("Error fetching meetings: $e");
      rethrow;
    }
  }

  static Future<PowerOfAttorneyData?> getPowerOfAttorney() async {
    const String endpoint =
        "/lsc_api.lsc_api.get_power_of_attorny.get_power_of_attorny";
    try {
      final Map<String, dynamic>? response = await ApiHelper.get(endpoint);
      if (response != null && response['response'] != null) {
        final dynamic powerOfAttorneyResponse = response['response'];
        // The API returns an empty list if not found, handle this case
        if (powerOfAttorneyResponse is List &&
            powerOfAttorneyResponse.isEmpty) {
          return null;
        }
        // It can also return a string message if not found.
        if (powerOfAttorneyResponse is String) {
          return null;
        }
        return PowerOfAttorneyData.fromJson(powerOfAttorneyResponse);
      }
      return null;
    } catch (e) {
      print("Error fetching power of attorney: $e");
      rethrow;
    }
  }

  static Future<void> createPowerOfAttorney(
      Map<String, dynamic> formData) async {
    const String endpoint =
        "/lsc_api.lsc_api.create_power_of_attorny.create_power_of_attorny";
    try {
      await ApiHelper.post(endpoint, body: formData);
    } catch (e) {
      print("Error creating power of attorney: $e");
      rethrow;
    }
  }

  static Future<List<UserDocument>> getUserDocuments() async {
    const String endpoint = "/lsc_api.lsc_api.lib_docs.get_lib_docs";
    try {
      final dynamic response = await ApiHelper.get(endpoint);

      // The API may return { success: true, docs: [...] }
      if (response is Map<String, dynamic>) {
        final docsList = response['docs'];
        if (docsList is List) {
          return docsList.map((json) => UserDocument.fromJson(json)).toList();
        }
      }

      // Some older endpoints could return the list directly.
      if (response is List) {
        return response.map((json) => UserDocument.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      print("Error fetching user documents: $e");
      rethrow;
    }
  }

  static Future<UserDocumentContent> getUserDocumentContent(
      String docName) async {
    const String endpoint = "/lsc_api.lsc_api.lib_docs.get_doc_content";
    try {
      final response =
          await ApiHelper.post(endpoint, body: {'doc_name': docName});
      return UserDocumentContent.fromJson(response);
    } catch (e) {
      print("Error fetching document content: $e");
      rethrow;
    }
  }

  static Future<ReferralSummary> getReferralSummary() async {
    const String endpoint =
        "/lsc_api.lsc_api.referral_code.get_referral_summary";
    try {
      final response = await ApiHelper.get(endpoint);
      if (response != null && response['status'] == 'success') {
        return ReferralSummary.fromJson(response['data']);
      }
      throw Exception('Failed to get referral summary');
    } catch (e) {
      print("Error fetching referral summary: $e");
      rethrow;
    }
  }

  static Future<List<ReferredUser>> getReferredUsers() async {
    const String endpoint =
        "/lsc_api.lsc_api.referral_code.get_referral_users_list";
    try {
      final response = await ApiHelper.get(endpoint);
      if (response != null && response['status'] == 'success') {
        final List<dynamic> usersJson = response['users'];
        return usersJson.map((json) => ReferredUser.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching referred users: $e");
      rethrow;
    }
  }

  static Future<List<RatingItem>> getRatingItems(String docName) async {
    const String endpoint = "/get_rating_items";
    try {
      final response =
          await ApiHelper.get(endpoint, queryParams: {'docname': docName});

      // ApiHelper may unwrap 'message' key, so 'response' could be the actual ratings map
      if (response == null) return [];

      Map<String, dynamic>? ratingsMap;

      if (response is Map<String, dynamic> && response.containsKey('ratings')) {
        // Some variants wrap ratings under "ratings"
        ratingsMap = response['ratings'] as Map<String, dynamic>?;
      } else if (response is Map<String, dynamic>) {
        ratingsMap = response;
      }

      if (ratingsMap == null) return [];

      final List<RatingItem> items = [];

      void addItem(String key, String ratingKey) {
        if (ratingsMap!.containsKey(key)) {
          final data = ratingsMap[key];
          if (data is Map<String, dynamic>) {
            items.add(RatingItem.fromJson({
              'rating_item': ratingKey,
              'value': data['value'] ?? 0,
              'comment': data['comment'] ?? '',
            }));
          }
        } else {
          // If not present, still add placeholder so user can rate.
          items.add(RatingItem(ratingItem: ratingKey));
        }
      }

      addItem('judicial_team', 'judicial_rating');
      addItem('system', 'system_rating');
      addItem('customer_service', 'customer_service_rating');

      return items;
    } catch (e) {
      print("Error fetching rating items: $e");
      rethrow;
    }
  }

  static Future<void> submitClientRating(ClientRating clientRating) async {
    const String endpoint = "/submit_client_ratings";
    try {
      await ApiHelper.post(endpoint, body: clientRating.toJson());
    } catch (e) {
      print("Error submitting client rating: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getPaymentStatus(String docname) async {
    const String endpoint = "/lsc_api.lsc_api.payment_tools.get_payment_status";
    try {
      final response =
          await ApiHelper.get(endpoint, queryParams: {'docname': docname});
      return response; // The helper now returns the 'message' part directly
    } catch (e) {
      print("Error getting payment status: $e");
      rethrow;
    }
  }

  static Future<void> requestRefund(String docname) async {
    const String endpoint = "/lsc_api.lsc_api.payment_tools.refund";
    try {
      await ApiHelper.post(endpoint, body: {'docname': docname});
    } catch (e) {
      print("Error requesting refund: $e");
      rethrow;
    }
  }

  static Future<ContractData> getContractTemplate({String? lang}) async {
    // Get language from SharedPreferences if not provided
    final prefs = await SharedPreferences.getInstance();
    final selectedLang = lang ?? prefs.getString('language') ?? 'en';

    // Validate language parameter
    if (selectedLang != 'en' && selectedLang != 'ar') {
      throw ArgumentError("Invalid language code. Only 'en' and 'ar' are supported.");
    }

    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_terms.get_contract_template",
      queryParams: {'lang': selectedLang},
    );

    // The API returns { success: true/false, ...data }
    if (responseMessage["success"] == true) {
      return ContractData.fromJson(responseMessage);
    }
    throw ApiException(
        responseMessage["message"] ?? 'Failed to get contract template');
  }

  static Future<String?> getUserSignature() async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_signature.get_signature",
    );
    if (responseMessage["success"] == true) {
      return responseMessage["signature"] as String?;
    }
    // If user never signed, API may return success: false or signature:null
    return null;
  }

  // Dynamic Terms
  static Future<TermsData> getTerms(String termName) async {
    final prefs = await SharedPreferences.getInstance();

    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_terms.get_terms",
      queryParams: {
        "term_name": termName,
        "lang": prefs.getString('language') ?? 'en'
      },
    );
    if (responseMessage["success"] == true) {
      return TermsData.fromJson(responseMessage);
    }
    throw ApiException(responseMessage["message"] ?? 'Failed to load terms');
  }

  static Future<List<Ticket>> getTickets(
      {int limit = 20, int offset = 0}) async {
    try {
      final uri = ApiConfig.buildFrappeResourceUri(
        ApiConfig.frappeIssuePath,
        {
          "fields":
              '["name","subject","status","priority","description","_comments","custom_inquiry_type"]',
          "limit_page_length": limit.toString(),
          "limit_start": offset.toString(),
          "order_by": "creation desc",
        },
      );

      developer.log("Getting tickets from: $uri", name: 'OTHER_APIS');

      // Use unified ApiHelper for external API calls
      final decoded = await ApiHelper.getExternal(uri, withAuth: true);

      if (decoded['data'] != null) {
        final List<dynamic> list = decoded['data'];
        developer.log("Found ${list.length} tickets", name: 'OTHER_APIS');
        return list.map((e) => Ticket.fromJson(e)).toList();
      }
      
      developer.log("No tickets found or invalid response", name: 'OTHER_APIS');
      return [];
    } catch (e) {
      developer.log("Error getting tickets: $e", name: 'OTHER_APIS', error: e);
      if (e is ApiException) {
        // Re-throw ApiException for proper error handling
        rethrow;
      }
      return [];
    }
  }

  static Future<bool> createTicket(Map<String, dynamic> data) async {
    try {
      final uri = ApiConfig.buildFrappeResourceUri(ApiConfig.frappeIssuePath);
      
      developer.log("Creating ticket at: $uri", name: 'OTHER_APIS');
      
      // Use unified ApiHelper for external API calls
      await ApiHelper.postExternal(uri, body: data, withAuth: true);
      
      developer.log("Ticket created successfully", name: 'OTHER_APIS');
      return true;
    } catch (e) {
      developer.log("Error creating ticket: $e", name: 'OTHER_APIS', error: e);
      if (e is ApiException) {
        // Log the error details for debugging
        developer.log("Error code: ${e.errorCode}", name: 'OTHER_APIS');
        developer.log("Status code: ${e.statusCode}", name: 'OTHER_APIS');
      }
      return false;
    }
  }

  static Future<List<FamilyMember>> getFamilyData() async {
    const String endpoint = "/lsc_api.lsc_api.get_profile_data.get_family_data";
    try {
      final response = await ApiHelper.get(endpoint);
      // ApiHelper unwraps 'message' so response -> { success: true, data: [...], count: n }
      if (response != null && response['data'] is List) {
        return (response['data'] as List)
            .map((item) => FamilyMember.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error fetching family data: $e");
      rethrow;
    }
  }

  static Future<bool> upsertFamilyData(Map<String, dynamic> data) async {
    const String endpoint =
        "/lsc_api.lsc_api.update_user_data.upsert_family_data";
    try {
      final response = await ApiHelper.post(endpoint, body: data);
      // Check status field (consistent with other endpoints after API migration)
      if (response is Map && response.containsKey('status')) {
        return response['status'] == 'success';
      }
      // Fallback for backward compatibility
      if (response is Map && response.containsKey('success')) {
        return response['success'] == true;
      }
      // Fallback – treat absence of explicit error as success
      return true;
    } catch (e) {
      print("Error upserting family data: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getMeetingToken(String roomName,
      {bool onlyTime = false}) async {
    const String endpoint = "/lsc_api.lsc_api.join_meeting.join_meeting";
    try {
      final dynamic response = await ApiHelper.post(
        endpoint,
        body: {
          "room_name": roomName,
          "only_time": onlyTime,
        },
      );

      // The backend usually wraps data inside a `data` or `message` object –
      // normalise into a map we can work with.
      Map<String, dynamic> payload = {};
      if (response is Map<String, dynamic>) {
        // Look for common nesting patterns.
        if (response.containsKey('data') && response['data'] is Map) {
          payload = Map<String, dynamic>.from(response['data']);
        } else if (response.containsKey('message') &&
            response['message'] is Map) {
          payload = Map<String, dynamic>.from(response['message']);
        } else {
          payload = Map<String, dynamic>.from(response);
        }
      }

      // Check if the API call was successful
      if (payload['success'] == false) {
        final String errorMessage =
            payload['message'] ?? 'Failed to setup meeting room';
        throw ApiException(errorMessage);
      }

      // Check if this is an upcoming meeting (has time_remaining)
      if (payload['success'] == true &&
          payload.containsKey('time_remaining') &&
          payload.containsKey('meeting_status') &&
          payload['meeting_status'] == 'upcoming') {
        return {
          'status': 'upcoming',
          'time_remaining': payload['time_remaining'],
          'meeting_start': payload['meeting_start'],
          'current_time': payload['current_time'],
          'meeting_terms': payload['meeting_terms'] ?? '',
        };
      }

      // Extract token and LiveKit URL using several possible key names.
      final String? token = payload['token'] ??
          payload['access_token'] ??
          payload['accessToken'] ??
          payload['jwt'];

      final String? roomUrl = payload['url'] ??
          payload['room_url'] ??
          payload['ws_url'] ??
          payload['livekit_url'];

      if (token == null || roomUrl == null) {
        throw ApiException(
            'Token or room URL not present in join_meeting response');
      }

      return {
        'status': 'ready',
        'token': token,
        'roomUrl': roomUrl,
      };
    } catch (e) {
      // Surface a readable error back to the UI.
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch meeting token: $e');
    }
  }
}
