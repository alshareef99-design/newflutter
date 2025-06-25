import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Models/paid_invoices.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/uploaded_documents.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Helper/utilities.dart';

import 'package:http/http.dart' as http;

class OtherApis {
  static getPaidInvoices() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";
    Uri url =
        urlHttpProvider("/lsc_api.lsc_api.get_paid_invoices.get_paid_invoices");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["status"] == "success") {
      try {
        List<PaidInvoices> returnedItems = [];
        List<dynamic> items = responseMessage["data"];
        items.forEach((ele) {
          returnedItems.add(PaidInvoices.fromJson(ele));
        });
        return returnedItems;
      } catch (ex) {
        throw ex;
      }
    } else {
      throw responseMessage["message"];
    }
  }

  static getNotifications() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token") ?? "";
    String lang = await prefs.getString("language") ?? "en";
    Uri url = urlHttpProvider(
        "/lsc_api.lsc_api.get_user_notifications.get_user_notifications");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    try {
      List<Noti> returnedItems = [];
      List<dynamic> items = response["message"];
      items.forEach((ele) {
        returnedItems.add(Noti.fromJson(ele));
      });
      return returnedItems;
    } catch (ex) {
      throw ex;
    }
  }

  static getAllPlans() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token") ?? "";
    String lang = await prefs.getString("language") ?? "en";
    Uri url =
        urlHttpProvider("/lsc_api.lsc_api.subscription_plan.get_subscriptions");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    print(responseMessage);
    if (responseMessage["message"] == "success") {
      try {
        List<Plans> returnedItems = [];
        List<dynamic> items = responseMessage["data"];
        items.forEach((ele) {
          returnedItems.add(Plans.fromJson(ele));
        });
        return returnedItems;
      } catch (ex) {
        throw ex;
      }
    } else {
      throw responseMessage["message"];
    }
  }

  static getMyData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token") ?? "";
    String lang = await prefs.getString("language") ?? "en";
    Uri url = urlHttpProvider("/lsc_api.lsc_api.get_profile_data.get_my_data");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["success"] == true) {
      return responseMessage["profile"];
    }
  }

  static getAttachments() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token") ?? "";
    String lang = await prefs.getString("language") ?? "en";
    Uri url = urlHttpProvider("/lsc_api.lsc_api.attach_file.get_attachments");
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["success"] == true) {
      try {
        List<UploadedDocuments> returnedItems = [];
        List<dynamic> items = responseMessage["attachments"];
        items.forEach((ele) {
          returnedItems.add(UploadedDocuments.fromJson(ele));
        });
        return returnedItems;
      } catch (ex) {
        throw ex;
      }
    }
  }

  static uploadDocuments( PlatformFile file) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";

    var url = urlHttpProvider("/lsc_api.lsc_api.attach_file.attach_file");

    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        "Content-Type": "multipart/form-data",
        "accept-language": lang,
        "authorization": "Bearer $token",
      });

    print(file);
    print(file.name);
    print(file.path);
    print(file.extension);
    request.files.add(
      await http.MultipartFile.fromPath(
        file.name,
        file.path!,
        filename: file.name,
        contentType: ServicesApis.getContentType(file.extension!),
      ),
    );
    print("request.files.length");
    print(request.files.length);
    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    print("responseBody");
    print(responseBody);
    Map<dynamic, dynamic> decodedResponse = jsonDecode(responseBody);
    print("decodedResponse");
    print(decodedResponse);
    Map<dynamic, dynamic> responseMessage = decodedResponse["message"];
    print("responseMessage");
    print(responseMessage);

    if (responseMessage["success"] ) {
      return true;
    } else {
      throw responseMessage["message"];
    }
  }
}
