import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:lsc/Models/available_slots.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/requests.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';

import 'package:http/http.dart' as http;
import '../Helper/utilities.dart';
import '../Models/service_category_files.dart';

class ServicesApis {
  static getTransactions({Map<dynamic, dynamic>? searchKeys}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";
    var url =
        urlHttpProvider("/lsc_api.lsc_api.get_transactions.get_transactions");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
      body: jsonEncode(searchKeys ?? {}),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    Map<dynamic, dynamic> responseMessage = response["message"];
    if (responseMessage["status"] == "success") {
      try {
        List<Requests> returnedItems = [];
        List<dynamic> items = responseMessage["requests"];
        print(items);
        items.forEach((ele) {
          returnedItems.add(Requests.fromJson(ele));
        });
        return returnedItems;
      } catch (ex) {
        throw ex;
      }
    } else {
      throw responseMessage["message"];
    }
  }

  static createComment(String requestId, String content,
      {PlatformFile? file}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";

    var url = urlHttpProvider("/lsc_api.lsc_api.comment_with_file.create_attached_comment");

    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        "Content-Type": "multipart/form-data",
        "accept-language": lang,
        "authorization": "Bearer $token",
      });

    request.fields["client_transaction"] = requestId;
    request.fields["comment_content"] = content;
    if (file != null) {
      print(file);
      print(file.name);
      print(file.path);
      print(file.extension);
      request.files.add(
        await http.MultipartFile.fromPath(
          file.name,
          file.path!,
          filename: file.name,
          contentType: getContentType(file.extension!),
        ),
      );
    }
    print("request.files.length");
    print(request.files.length);
    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    print(responseBody);
    Map<dynamic, dynamic> decodedResponse = jsonDecode(responseBody);
    Map<dynamic, dynamic> responseMessage = decodedResponse["message"];

    if (responseMessage["status"] == "success") {
      return responseMessage["message"];
    } else {
      throw responseMessage["message"];
    }

  }

  static getCategories({String? parent}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";
    Uri url;
    if (parent != null) {
      url = urlHttpProviderQuery(
          "/lsc_api.lsc_api.get_service_cats.get_categories",
          queryParams: {'parent': parent});
    } else {
      url = urlHttpProvider("/lsc_api.lsc_api.get_service_cats.get_categories");
    }
    var request = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    if (response["message"] != null) {
      try {
        List<ServiceCategory> returnedItems = [];
        List<dynamic> items = response["message"];
        items.forEach((ele) {
          returnedItems.add(ServiceCategory.fromJson(ele));
        });
        return returnedItems;
      } catch (ex) {
        throw ex;
      }
    } else {
      throw "Something Went Wrong";
    }
  }

  static getAvailableDates(String date, String item) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";
    var url = urlHttpProvider(
        "/lsc_api.lsc_api.doctype.employee_appointment.employee_appointment.get_availability_data");
    var request = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept-language": lang,
        "authorization": "Bearer $token"
      },
      body: jsonEncode(
        {
          "date": date,
          "item": "Remote consultation",
        },
      ),
    );
    Map<dynamic, dynamic> response = jsonDecode(await request.body);
    if (response["exc_type"] != null) {
      throw "No Available Times";
    }
    Map<dynamic, dynamic> responseMessage = response["message"];
    List<dynamic> responseDetails = responseMessage["slot_details"];
    List<dynamic> responseAvail_slot = responseDetails.first["avail_slot"];
    List<AvailableSlots> dat = [];
    responseAvail_slot.forEach((ele) {
      dat.add(AvailableSlots.fromJson(ele));
    });
    return dat;
  }

  static Future<String> createTransaction(
    Map<String, String> fields,
    List<ServiceCategoryFiles> files,
  ) async {
    print(files);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = await prefs.getString("token")!;
    String lang = await prefs.getString("language") ?? "en";

    var url = urlHttpProvider(
        "/lsc_api.lsc_api.upsert_transaction.create_transaction");

    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        "Content-Type": "multipart/form-data",
        "accept-language": lang,
        "authorization": "Bearer $token",
      });

    fields.forEach((key, value) {
      request.fields[key] = value;
    });
    for (var fileData in files) {
      print(fileData.file);
      final platformFile = fileData.file;
      print(platformFile);

      request.files.add(
        await http.MultipartFile.fromPath(
          fileData.fileName,
          platformFile!.path!,
          filename: platformFile.name,
          contentType: getContentType(platformFile.extension!),
        ),
      );
    }

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    print(responseBody);
    Map<dynamic, dynamic> decodedResponse = jsonDecode(responseBody);
    Map<dynamic, dynamic> responseMessage = decodedResponse["message"];

    if (responseMessage["status"] == "success") {
      return responseMessage["message"];
    } else {
      print(responseMessage["Error"]);
      throw responseMessage["Error"];
    }
  }

  static MediaType?  getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'pdf':
        return MediaType('application', 'pdf');
      case 'doc':
        return MediaType('application', 'msword');
      default:
        return null;
    }
  }
}
