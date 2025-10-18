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

    developer.log(
      '=============== LOGIN RESPONSE ===============',
      name: 'AUTH',
    );
    developer.log(
      'Response Type: ${responseMessage.runtimeType}',
      name: 'AUTH',
    );
    developer.log(
      'Response Keys: ${responseMessage.keys.toList()}',
      name: 'AUTH',
    );
    developer.log(
      'Status: ${responseMessage["status"]}',
      name: 'AUTH',
    );
    developer.log(
      'Has token: ${responseMessage.containsKey("token")}',
      name: 'AUTH',
    );
    developer.log(
      'Token value: ${responseMessage["token"]}',
      name: 'AUTH',
    );
    developer.log(
      '==============================================',
      name: 'AUTH',
    );

    if (responseMessage["status"] == "success") {
      await prefs.setString("token", responseMessage["token"]);
      await prefs.setString("api_secret", responseMessage["api_secret"]);
      
      // Store Firebase-related tokens
      if (responseMessage.containsKey("firebase_token")) {
        await prefs.setString("firebase_token", responseMessage["firebase_token"]);
      }
      if (responseMessage.containsKey("socket_url")) {
        await prefs.setString("socket_url", responseMessage["socket_url"]);
      }
      if (responseMessage.containsKey("socket_token")) {
        await prefs.setString("socket_token", responseMessage["socket_token"]);
      }
      
      var token = responseMessage["token"];

      developer.log(
        'Token saved to SharedPreferences: $token',
        name: 'AUTH',
      );

      // We can parallelize these calls
      final userFuture = getLoggedUserData(token, responseMessage);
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

  static Future<Users> getLoggedUserData(String token, Map<String, dynamic> loginResponse) async {
    // This method is now only called internally by login, with a token.
    // For external use, we'd make a new method that gets the token itself.
    final responseMessage = await ApiHelper.get(
      "/lsc_api.lsc_api.get_user_data.get_user_data",
      withAuth: true, // This now correctly uses the token via ApiHelper
    );
    
    developer.log(
      '=============== GET USER DATA RESPONSE ===============',
      name: 'AUTH',
    );
    developer.log(
      'Response Type: ${responseMessage.runtimeType}',
      name: 'AUTH',
    );
    developer.log(
      'Response Keys: ${responseMessage.keys.toList()}',
      name: 'AUTH',
    );
    developer.log(
      'Has user_data: ${responseMessage.containsKey("user_data")}',
      name: 'AUTH',
    );
    developer.log(
      'user_data type: ${responseMessage["user_data"]?.runtimeType}',
      name: 'AUTH',
    );
    developer.log(
      '======================================================',
      name: 'AUTH',
    );
    
    // Merge user data with Firebase tokens from login response
    final userData = Users.fromJson({
      ...responseMessage["user_data"],
      'firebase_token': loginResponse['firebase_token'],
      'socket_url': loginResponse['socket_url'],
      'socket_token': loginResponse['socket_token'],
    });
    
    return userData;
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
    const String endpoint = "/lsc_api.lsc_api.subscription_plan.create_subscription";
    
    developer.log("=== CREATE_SUBSCRIPTION REQUEST ===", name: 'AUTH');
    developer.log("Endpoint: $endpoint", name: 'AUTH');
    developer.log("Request Body: ${jsonEncode({"data": fields})}", name: 'AUTH');
    developer.log("=====================================", name: 'AUTH');

    try {
      // Use unified ApiHelper - it handles auth automatically
      final data = await ApiHelper.post(
        endpoint,
        body: {"data": fields},
        withAuth: true,
      );

      developer.log("=== CREATE_SUBSCRIPTION SUCCESS ===", name: 'AUTH');
      developer.log("Response data: $data", name: 'AUTH');
      developer.log("=====================================", name: 'AUTH');

      // With new unified format, data should contain sales_invoice
      if (data != null && data["sales_invoice"] != null) {
        return data["sales_invoice"];
      }

      // Fallback - check if it's wrapped in data field
      if (data != null && data["data"] != null && data["data"]["sales_invoice"] != null) {
        return data["data"]["sales_invoice"];
      }

      // If data structure is unexpected
      throw ApiException("Unexpected response structure while creating subscription.");
      
    } catch (e) {
      developer.log("=== CREATE_SUBSCRIPTION ERROR ===", name: 'AUTH', error: e);
      
      if (e is ApiException) {
        // Handle specific error cases
        if (e.message.contains("already")) {
          throw ApiException(
            e.message,
            errorCode: 'ALREADY_SUBSCRIBED',
          );
        }
        rethrow;
      }
      
      throw ApiException("Failed to create subscription: $e");
    }
  }

  static Future<String> upsertSubscriptionPayment(
      String salesInvoiceName) async {
    const String endpoint = "/lsc_api.lsc_api.subscription_plan.pay_subscription";
    
    developer.log("=== PAY_SUBSCRIPTION REQUEST ===", name: 'AUTH');
    developer.log("Sales Invoice: $salesInvoiceName", name: 'AUTH');

    try {
      // Use unified ApiHelper
      final data = await ApiHelper.post(
        endpoint,
        body: {
          "data": {"sales_invoice": salesInvoiceName}
        },
        withAuth: true,
      );

      developer.log("=== PAY_SUBSCRIPTION SUCCESS ===", name: 'AUTH');
      developer.log("Response data: $data", name: 'AUTH');

      // With new unified format, transaction should be in data
      if (data != null && data["transaction"] != null) {
        return data["transaction"];
      }

      // Fallback - check if it's wrapped in data field
      if (data != null && data["data"] != null && data["data"]["transaction"] != null) {
        return data["data"]["transaction"];
      }

      throw ApiException("Transaction ID not found in response");
      
    } catch (e) {
      developer.log("=== PAY_SUBSCRIPTION ERROR ===", name: 'AUTH', error: e);
      
      if (e is ApiException) {
        rethrow;
      }
      
      throw ApiException("Failed to process subscription payment: $e");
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
