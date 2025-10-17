// EXAMPLE: Updated auth.dart to use new unified API response format
// This file demonstrates how to migrate from the old response handling to the new standardized format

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

class AuthorizationUpdated {
  /// Updated login method using new API response format
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      // Use postResponse to get full ApiResponse object
      final response = await ApiHelper.postResponse(
        "/lsc_api.lsc_api.login.login",
        body: {
          "data": {"username": username, "password": password}
        },
        withAuth: false,
      );

      if (response.success) {
        // Access data from the standardized response
        final data = response.data;
        final token = data['token'];
        final apiSecret = data['api_secret'];

        await prefs.setString("token", token);
        await prefs.setString("api_secret", apiSecret);

        // Parallelize user data fetching
        final userFuture = getLoggedUserData(token);
        final subscriptionFuture = getLoggedUserSubscription(token);

        final user = await userFuture;
        final subscription = await subscriptionFuture;

        return {
          "user": user,
          "subscription": subscription,
          "token": token,
          "message": response.message ?? "Login successful",
          "server_url": urlHttpProvider('').toString(),
        };
      }
      
      // This shouldn't happen as ApiHelper throws on error, but kept for safety
      throw ApiException('Login failed');
      
    } catch (e) {
      if (e is ApiException) {
        // Enhanced error handling with error codes
        developer.log(
          'Login failed: ${e.message}',
          name: 'AUTH',
          error: e.errorCode,
        );
      }
      rethrow;
    }
  }

  /// Updated getLoggedUserData using new response format
  static Future<Users> getLoggedUserData(String token) async {
    try {
      // Option 1: Simple - let ApiHelper extract data
      final data = await ApiHelper.get(
        "/lsc_api.lsc_api.get_user_data.get_user_data",
        withAuth: true,
      );
      
      // With new backend format, user_data should be in the data field
      return Users.fromJson(data['user_data'] ?? data);
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to get user data: ${e.message}',
          name: 'AUTH',
        );
      }
      rethrow;
    }
  }

  /// Updated getLoggedUserSubscription using new response format
  static Future<SubscriptionPlan?> getLoggedUserSubscription(
      String token) async {
    try {
      final data = await ApiHelper.get(
        "/lsc_api.lsc_api.subscription_plan.get_subscription_status",
        withAuth: true,
      );
      
      // Check if subscription exists in the data
      if (data != null && data['subscription'] != null) {
        return SubscriptionPlan.fromJson(data['subscription']);
      }
      
      return null;
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to get subscription: ${e.message}',
          name: 'AUTH',
        );
      }
      return null; // Return null on error instead of throwing
    }
  }

  /// Updated verify method - cleaner with new response format
  static Future<dynamic> verify(String nationalID) async {
    try {
      // With new format, ApiHelper automatically throws on failure
      final data = await ApiHelper.post(
        "/lsc_api.lsc_api.nafath_callback.request_verification",
        body: {"id": nationalID},
        withAuth: false,
      );
      
      // Data is automatically extracted from response.data
      return data;
      
    } catch (e) {
      if (e is ApiException) {
        // Error message is already user-friendly from backend
        developer.log(
          'Verification failed: ${e.message}',
          name: 'AUTH',
          error: e.errorCode,
        );
      }
      rethrow;
    }
  }

  /// Updated getCallBack - simplified with automatic error handling
  static Future<dynamic> getCallBack(String requestID) async {
    try {
      // ApiHelper now handles success/error automatically
      final data = await ApiHelper.post(
        "/lsc_api.lsc_api.nafath_callback.get_data",
        body: {"request_id": requestID},
        withAuth: false,
      );
      
      return data;
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to get callback data: ${e.message}',
          name: 'AUTH',
        );
      }
      rethrow;
    }
  }

  /// Updated registerUser - cleaner with new response format
  static Future<String> registerUser(Map<String, dynamic> fields) async {
    try {
      final response = await ApiHelper.postResponse(
        "/lsc_api.lsc_api.register.register",
        body: {"data": fields},
        withAuth: false,
      );
      
      // Return success message from response
      return response.message ?? 'Registration successful';
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Registration failed: ${e.message}',
          name: 'AUTH',
          error: e.errorCode,
        );
        
        // If validation error, you can access field details
        if (e.errorCode == 'VALIDATION_ERROR' && e.details != null) {
          // Handle field-specific errors
          developer.log('Validation errors: ${e.details}', name: 'AUTH');
        }
      }
      rethrow;
    }
  }

  /// Updated sendSms with better error handling
  static Future<String> sendSms(
    Map<String, dynamic> fields, {
    bool withToken = false,
  }) async {
    try {
      final data = await ApiHelper.post(
        "/lsc_api.lsc_api.sms_api.sms_api",
        body: fields,
        withAuth: withToken,
      );
      
      // OTP should be in the data
      return data['otp']?.toString() ?? '';
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to send SMS: ${e.message}',
          name: 'AUTH',
        );
      }
      rethrow;
    }
  }

  /// Updated validateOTP - returns bool directly
  static Future<bool> validateOTP(
    Map<String, dynamic> fields, {
    bool withToken = false,
  }) async {
    try {
      // If request succeeds, OTP is valid
      await ApiHelper.post(
        "/lsc_api.lsc_api.sms_api.validateOTP",
        body: fields,
        withAuth: withToken,
      );
      
      return true;
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'OTP validation failed: ${e.message}',
          name: 'AUTH',
        );
        
        // Return false instead of throwing for easier handling
        return false;
      }
      rethrow;
    }
  }

  /// Updated upsertSignature - cleaner implementation
  static Future<void> upsertSignature(String img) async {
    try {
      await ApiHelper.post(
        "/lsc_api.lsc_api.insert_signature.insert_signature",
        body: {"signature": img},
        withAuth: true,
      );
      
      developer.log('Signature uploaded successfully', name: 'AUTH');
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to upload signature: ${e.message}',
          name: 'AUTH',
        );
      }
      rethrow;
    }
  }

  /// NEW: Example of using getResponse for full control
  static Future<Map<String, dynamic>> loginWithFullResponse(
      String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      final response = await ApiHelper.postResponse(
        "/lsc_api.lsc_api.login.login",
        body: {
          "data": {"username": username, "password": password}
        },
        withAuth: false,
      );

      if (response.success) {
        final data = response.data;
        final token = data['token'];

        await prefs.setString("token", token);

        return {
          "success": true,
          "token": token,
          "message": response.message,
          "data": data,
        };
      }

      return {
        "success": false,
        "message": response.message ?? "Login failed",
      };
      
    } catch (e) {
      if (e is ApiException) {
        return {
          "success": false,
          "message": e.message,
          "error_code": e.errorCode,
        };
      }
      
      return {
        "success": false,
        "message": "An unexpected error occurred",
      };
    }
  }

  /// NEW: Example of handling paginated family members
  static Future<List<FamilyMember>> getFamilyMembers({int page = 1}) async {
    try {
      final response = await ApiHelper.getResponse(
        "/lsc_api.lsc_api.family.get_members",
        queryParams: {'page': page.toString()},
        withAuth: true,
      );

      if (response.success) {
        final members = (response.data as List)
            .map((json) => FamilyMember.fromJson(json))
            .toList();

        // Access pagination info if needed
        if (response.isPaginated) {
          developer.log(
            'Loaded page ${response.currentPage} of ${response.totalCount} members',
            name: 'AUTH',
          );
        }

        return members;
      }

      return [];
      
    } catch (e) {
      if (e is ApiException) {
        developer.log(
          'Failed to load family members: ${e.message}',
          name: 'AUTH',
        );
      }
      return [];
    }
  }
}

/// MIGRATION NOTES:
/// 
/// 1. Main Changes:
///    - Use ApiHelper.postResponse() / getResponse() for full ApiResponse object
///    - Access data via response.data instead of response['message'] or response['data']
///    - Errors are now automatically thrown by ApiHelper - no need to check response['status']
///    - Enhanced error information available through ApiException properties
/// 
/// 2. Benefits:
///    - Cleaner code - less manual success/error checking
///    - Consistent error handling across all endpoints
///    - Better error messages from backend
///    - Access to error codes for specific error handling
///    - Built-in pagination support
/// 
/// 3. Backward Compatibility:
///    - Existing code continues to work with ApiHelper.get() and ApiHelper.post()
///    - Gradually migrate methods as backend endpoints are updated
///    - Can mix old and new patterns during transition
/// 
/// 4. Testing:
///    - Test error scenarios to ensure proper error handling
///    - Verify success messages are displayed correctly
///    - Check that data extraction works as expected
///    - Test pagination if applicable
