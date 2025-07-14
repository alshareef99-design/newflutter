import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:lsc/Helper/api_helper.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/branches.dart';
import 'package:lsc/Models/family_member.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Models/users.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Authorization {
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.login.login",
      body: {
        "data": {"username": username, "password": password}
      },
      withAuth: false, // Login doesn't require a token
    );

    if (responseMessage["status"] == "success") {
      await prefs.setString("token", responseMessage["token"]);
      await prefs.setString("api_secret", responseMessage["api_secret"]);
      var token = responseMessage["token"];

      // We can parallelize these calls
      final userFuture = getLoggedUserData(token);
      final subscriptionFuture = getLoggedUserSubscription(token);

      final user = await userFuture;
      final subscription = await subscriptionFuture;

      return {
        "user": user,
        "subscription": subscription,
        "token": token,
        "responseMessage": responseMessage,
        "server_url": urlHttpProvider('').toString(),
      };
    } else {
      throw ApiException(responseMessage["message"]);
    }
  }

  static Future<Users> getLoggedUserData(String token) async {
    // This method is now only called internally by login, with a token.
    // For external use, we'd make a new method that gets the token itself.
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_user_data.get_user_data",
      withAuth: true, // This now correctly uses the token via ApiHelper
    );
    return Users.fromJson(responseMessage["user_data"]);
  }

  static Future<SubscriptionPlan?> getLoggedUserSubscription(
      String token) async {
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.subscription_plan.get_subscription_status",
      withAuth: true,
    );
    if (responseMessage["data"] != null &&
        responseMessage["data"]["subscription"] != null) {
      return SubscriptionPlan.fromJson(responseMessage["data"]["subscription"]);
    }
    return null;
  }

  static Future<dynamic> verify(String nationalID) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.nafath_callback.request_verification",
      body: {"id": nationalID},
      withAuth: false,
    );
    if (responseMessage["success"]) {
      return responseMessage;
    } else {
      throw ApiException(responseMessage["status"] ??
          responseMessage["error"] ??
          'Verification failed');
    }
  }

  static Future<dynamic> getCallBack(String requestID) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.nafath_callback.get_data",
      body: {"request_id": requestID},
      withAuth: false,
    );
    if (responseMessage["success"] == true) {
      return responseMessage["data"];
    } else {
      throw ApiException(
          responseMessage["error"] ?? 'Failed to get callback data');
    }
  }

  static Future<dynamic> registerUser(Map<String, dynamic> fields) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.register.register",
      body: {"data": fields},
      withAuth: false,
    );
    if (responseMessage["status"] != "fail") {
      return responseMessage["message"];
    } else {
      throw ApiException(responseMessage["message"]);
    }
  }

  static Future<dynamic> sendSms(Map<String, dynamic> fields,
      {bool withToken = false}) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.sms_api.sms_api",
      body: fields,
      withAuth: withToken,
    );
    if (responseMessage["success"] == true) {
      return responseMessage["otp"];
    } else {
      throw ApiException(responseMessage["message"]);
    }
  }

  static Future<bool> validateOTP(Map<String, dynamic> fields,
      {bool withToken = false}) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.sms_api.validateOTP",
      body: fields,
      withAuth: withToken,
    );
    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw ApiException(responseMessage["message"]);
    }
  }

  static Future<void> upsertSignature(String img) async {
    await ApiHelper.post(
      "/lsc_api.lsc_api.insert_signature.insert_signature",
      body: {"signature": img},
      withAuth: true,
    );
    // No return value needed, ApiHelper throws on failure.
  }

  static Future<bool> resetPassword(Map<String, dynamic> fields) async {
    final responseMessage = await ApiHelper.post(
      "/lsc_api.lsc_api.forget_password.reset_password",
      body: fields,
      withAuth: false, // This call does not require an auth token
    );
    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw ApiException(
          responseMessage["message"] ?? 'Failed to reset password');
    }
  }

  static Future<String> upsertSubscription(Map<dynamic, dynamic> fields) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString("token")!;
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.subscription_plan.create_subscription");

    // Log request data
    developer.log("=== CREATE_SUBSCRIPTION REQUEST ===");
    developer.log("URL: $url");
    developer.log(
        "Token: ${token.substring(0, 10)}..."); // Log first 10 chars for security
    developer.log("Request Body: ${jsonEncode({"data": fields})}");
    developer.log("=====================================");

    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token",
      },
      body: jsonEncode({"data": fields}),
    );

    // Log response data
    developer.log("=== CREATE_SUBSCRIPTION RESPONSE ===");
    developer.log("Status Code: ${request.statusCode}");
    developer.log("Response Body: ${request.body}");
    developer.log("=====================================");

    Map<dynamic, dynamic> response = jsonDecode(request.body);
    Map<String, dynamic> responseMessage =
        Map<String, dynamic>.from(response["message"] ?? {});

    // Success criteria – some endpoints return `{ status:"success", ... }`,
    // others only return `{ success:true, ... }`. Accept either variant.
    final bool apiIndicatesSuccess = (responseMessage["status"] != null &&
            responseMessage["status"].toString().toLowerCase() == "success") ||
        (responseMessage["success"] == true);

    if (apiIndicatesSuccess) {
      final Map<String, dynamic>? data = responseMessage["data"];
      if (data != null && data.containsKey("sales_invoice")) {
        return data["sales_invoice"];
      }
      // If API says success but data missing, treat as error
      throw "Unexpected response structure while creating subscription.";
    }

    // If already subscribed handle explicitly for better UX
    if (responseMessage["already_subscribed"] == true) {
      throw responseMessage["message"] ??
          "You already have an active or pending subscription.";
    }

    // Generic fallback
    throw responseMessage["message"] ?? "Failed to create subscription";
  }

  static Future<String> upsertSubscriptionPayment(
      String salesInvoiceName) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString("token")!;
    var url =
        urlHttpProvider("/lsc_api.lsc_api.subscription_plan.pay_subscription");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token",
      },
      body: jsonEncode({
        "data": {"sales_invoice": salesInvoiceName}
      }),
    );
    Map<dynamic, dynamic> response = jsonDecode(request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["status"] == "success") {
      Map<dynamic, dynamic> responseMessageData = responseMessage["data"];
      return responseMessageData["transaction"];
    } else {
      throw responseMessage["message"];
    }
  }

  static Future<void> updateUserData(Map<String, dynamic> data) async {
    const String endpoint =
        "/lsc_api.lsc_api.update_user_data.update_user_data";
    try {
      await ApiHelper.post(endpoint, body: {'data': data});
    } catch (e) {
      print("Error updating user data: $e");
      rethrow;
    }
  }

  static Future<List<FamilyMember>> getFamilyData() async {
    const String endpoint = "/lsc_api.lsc_api.get_profile_data.get_family_data";
    try {
      final response = await ApiHelper.get(endpoint);
      if (response != null &&
          response['message']?['success'] == true &&
          response['message']?['family_data'] != null) {
        final List<dynamic> familyJson = response['message']['family_data'];
        return familyJson.map((json) => FamilyMember.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching family data: $e");
      rethrow;
    }
  }

  static Future<void> upsertFamilyData(FamilyMember member) async {
    const String endpoint =
        "/lsc_api.lsc_api.update_user_data.upsert_family_data";
    try {
      await ApiHelper.post(endpoint, body: member.toJson());
    } catch (e) {
      print("Error upserting family data: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> requestNafathVerification(
      String nationalId) async {
    const String endpoint =
        "/lsc_api.lsc_api.nafath_callback.request_verification";
    try {
      final response = await ApiHelper.post(endpoint, body: {'id': nationalId});
      if (response['message']?['success'] == true) {
        return response['message'];
      }
      throw Exception(
          response['message']?['message'] ?? 'Failed to request verification');
    } catch (e) {
      print("Error requesting Nafath verification: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getNafathData(String requestId) async {
    const String endpoint = "/lsc_api.lsc_api.nafath_callback.get_data";
    try {
      final response =
          await ApiHelper.post(endpoint, body: {'request_id': requestId});
      return response['message']; // This will contain success status and data
    } catch (e) {
      print("Error getting Nafah data: $e");
      rethrow;
    }
  }

  static Future<void> disableUser() async {
    const String endpoint = "/lsc_api.lsc_api.delete_user.disable_user";
    try {
      await ApiHelper.post(endpoint, body: {});
    } catch (e) {
      print("Error disabling user: $e");
      rethrow;
    }
  }
}
