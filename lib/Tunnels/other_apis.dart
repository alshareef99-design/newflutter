import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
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

import '../Helper/utilities.dart';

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
    const String endpoint = "/lsc_api.lsc_api.get_user_data.get_user_data";
    try {
      final response = await ApiHelper.get(endpoint);
      if (response != null && response['user_data'] != null) {
        return response['user_data'];
      }
      throw Exception('User data not found in response');
    } catch (e) {
      print("Error fetching user data: $e");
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

  static Future<bool> uploadDocuments(PlatformFile file) async {
    final multipartFile = await http.MultipartFile.fromPath(
      file.name, // This is used as the field name in the form-data
      file.path!,
      filename: file.name,
      contentType: ServicesApis.getContentType(file.extension!),
    );

    final responseMessage = await ApiHelper.multipart(
      "/lsc_api.lsc_api.attach_file.attach_file",
      fields: {}, // No extra fields for this call
      files: [multipartFile],
    );

    if (responseMessage["success"]) {
      return true;
    } else {
      throw ApiException(
          responseMessage["message"] ?? 'Failed to upload document');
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
    const String endpoint = "/lsc_api.lsc_api.meeting_api.get_meetings";
    try {
      final List<dynamic> meetingsJson =
          await ApiHelper.post(endpoint, body: {});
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
      final List<dynamic> response = await ApiHelper.get(endpoint);
      return response.map((json) => UserDocument.fromJson(json)).toList();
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
    final String endpoint = "/get_rating_items?docname=$docName";
    try {
      final response = await ApiHelper.get(endpoint);
      if (response != null && response['status'] == 'success') {
        final List<dynamic> itemsJson = response['ratings'];
        return itemsJson.map((json) => RatingItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching rating items: $e");
      rethrow;
    }
  }

  static Future<void> submitClientRating(ClientRating clientRating) async {
    const String endpoint = "/lsc_api.lsc_api.client_review.set_client_review";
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
}
