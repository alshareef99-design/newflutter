import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/branches.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Models/users.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Authorization {
  static login(String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var url = urlHttpProvider("/lsc_api.lsc_api.login.login");
    var request = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "data": {"username": username, "password": password}
      }),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["status"] == "success") {
      try {
        await prefs.setString("token", responseMessage["token"]);
        await prefs.setString("api_secret", responseMessage["api_secret"]);
        var token = responseMessage["token"];
        return {
          "user": await getLoggedUserData(token),
          "subscription": await getLoggedUserSubscription(token),
          "token": token,
          "responseMessage": responseMessage
        };
      } catch (ex) {
        throw ex;
      }
    } else {
      throw responseMessage["message"];
    }
  }

  static getLoggedUserData(String token) async {
    var url = urlHttpProvider("/lsc_api.lsc_api.get_user_data.get_user_data");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    if (response["message"] != null) {
      Map<String, dynamic> responseMessage = response["message"];
      return Users.fromJson(responseMessage["user_data"]);
    } else {
      throw "Something Went Wrong";
    }
  }

  static getLoggedUserSubscription(String token) async {
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.subscription_plan.get_subscription_status");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print(response);
    if (response["message"] != null) {
      Map<String, dynamic> responseMessage = response["message"];
      print(responseMessage);
      Map<String, dynamic> responseData = responseMessage["data"];
      if (responseData["subscription"] != null) {
        return SubscriptionPlan.fromJson(responseData["subscription"]);
      } else {
        return null;
      }
    } else {
      throw "Something Went Wrong";
    }
  }

  static verify(String nationalID) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.nafath_callback.request_verification");
    var request = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": nationalID.toString()}),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["success"]) {
      return responseMessage;
    } else {
      throw responseMessage["status"] ?? responseMessage["error"];
    }
  }

  static getCallBack(String requestID) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var url = urlHttpProvider("/lsc_api.lsc_api.nafath_callback.get_data");
    var request = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"request_id": requestID.toString()}),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["success"] == true) {
      return responseMessage["data"];
    } else {
      throw responseMessage["error"];
    }
  }

  static getBranches() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";
    var url = urlHttpProviderQuery(
        "/lsc_api.lsc_api.get_linked_data.get_branches",
        queryParams: {"lang": lang});
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token"
      },
    );
    print("getBranches");
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print(responseMessage);
    if (responseMessage["status"] == "success") {
      List<Branches> bran = [];
      List<dynamic> items = responseMessage["branches"];
      items.forEach((ele) {
        bran.add(Branches.fromJson(ele));
      });
      return bran;
    } else {
      throw responseMessage["error"];
    }
  }

  static registerUser(Map<dynamic, dynamic> fields) async {
    var url = urlHttpProvider("/lsc_api.lsc_api.register.register");
    var request = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"data": fields}),
    );
    print("body");
    print(jsonEncode({"data": fields}));
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["status"] != "fail") {
      return responseMessage["message"];
    } else {
      throw responseMessage["message"];
    }
  }

  static sendSms(Map<dynamic, dynamic> fields, {bool withToken = false}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    var url = urlHttpProvider("/lsc_api.lsc_api.sms_api.sms_api");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token"
      },
      body: jsonEncode(fields),
    );
    print("body");
    print(request.headers.keys);
    print(jsonEncode(fields));
    ;
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["success"] == true) {
      return responseMessage["otp"];
    } else {
      throw responseMessage["message"];
    }
  }

  static validateOTP(Map<dynamic, dynamic> fields,
      {bool withToken = false}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    var url = urlHttpProvider("/lsc_api.lsc_api.sms_api.validateOTP");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": withToken ? "Bearer $token" : ""
      },
      body: jsonEncode(fields),
    );
    print("body");
    print(jsonEncode(fields));
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw responseMessage["message"];
    }
  }

  static upsertSignature(String img) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    var url =
        urlHttpProvider("/lsc_api.lsc_api.insert_signature.insert_signature");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token",
      },
      body: jsonEncode({"signature": img}),
    );
    print("body");
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw responseMessage["message"];
    }
  }

  static resetPassword(Map<dynamic, dynamic> fields) async {
    var url =
        urlHttpProvider("/lsc_api.lsc_api.forget_password.reset_password");
    var request = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(fields),
    );
    print("body");
    print(jsonEncode(fields));
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    print("response");
    print(response);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print("responseMessage");
    print(responseMessage);
    if (responseMessage["success"] == true) {
      return true;
    } else {
      throw responseMessage["message"];
    }
  }

  static upsertSubscription(Map<dynamic, dynamic> fields) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.subscription_plan.create_subscription");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token",
      },
      body: jsonEncode({"data": fields}),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["status"] == "success") {
      Map<dynamic, dynamic> responseMessageData = responseMessage["data"];
      return responseMessageData["sales_invoice"];
    } else {
      throw responseMessage["message"];
    }
  }
  static upsertSubscriptionPayment(String salesInvoiceName) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.subscription_plan.pay_subscription");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "authorization": "Bearer $token",
      },
      body: jsonEncode({"data": {"sales_invoice":salesInvoiceName}}),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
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

}
