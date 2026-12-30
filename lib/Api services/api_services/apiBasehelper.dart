import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart';

import '../../Helper/test_otp.dart';

import 'apiConstants.dart';

ApiBaseHelper apiBaseHelper = ApiBaseHelper();

class ApiException implements Exception {
  ApiException(this.errorMessage);

  String errorMessage;

  @override
  String toString() {
    return errorMessage;
  }
}

class ApiBaseHelper {
  Future<dynamic> postMultipartAPICall(Uri url, Map<String, String> fields,
      List<Map<String, dynamic>> files) async {
    var responseJson;

    try {
      var request = MultipartRequest('POST', url);

      // Add fields to the request
      request.fields.addAll(fields);
      if (files.isNotEmpty) {
        for (var i = 0; i < files.length; i++) {
          request.files.add(await MultipartFile.fromPath(
              files[i]['key'], files[i]['filePath']));
        }
      }
      request.headers.addAll(headers);
      // Send the request
      var response = await request.send().timeout(Duration(seconds: 50));
      // Read the response
      var responseString = await response.stream.bytesToString();

      responseJson = _response(Response(responseString, response.statusCode));
    } on SocketException catch (e) {
      throw ApiException('No Internet connection');
    } on TimeoutException {
      throw ApiException('Something went wrong, Server not Responding');
    } on Exception catch (e) {
      throw ApiException('Something Went wrong with ${e.toString()}');
    }

    return responseJson;
  }

  Future<dynamic> postFormMultipartAPICall(
      Uri url, Map<String, String> fields) async {
    return postMultipartAPICall(url, fields, []);
  }

  Future<dynamic> postAPICall(Uri url, Map param) async {
    var responseJson;

    try {
      final response =
          await post(url, body: param.isNotEmpty ? param : [], headers: headers)
              .timeout(const Duration(seconds: timeOut));
      responseJson = _response(response);
    } on SocketException catch (e) {
      throw ApiException('No Internet connection');
    } on TimeoutException {
      throw ApiException('Something went wrong, Server not Responding');
    } on Exception catch (e) {
      throw ApiException('Something Went wrong with ${e.toString()}');
    }
    return responseJson;
  }

  Future<dynamic> getAPICall(Uri url) async {
    var responseJson;
    try {
      final response = await get(url, headers: headers)
          .timeout(const Duration(seconds: timeOut));

      responseJson = _response(response);
    } on SocketException catch (e) {
      throw ApiException('No Internet connection');
    } on TimeoutException {
      throw ApiException('Something went wrong, Server not Responding');
    } on Exception catch (e) {
      throw ApiException('Something Went wrong with ${e.toString()}');
    }
    return responseJson;
  }

  dynamic _response(Response response) {
    final body = response.body.toString();
    if (response.statusCode == 200) {
      return TestOtp.read(json.decode(body));
    }

    try {
      final decoded = json.decode(body);
      if (decoded is Map<String, dynamic> && decoded.containsKey('message')) {
        return decoded;
      }
    } catch (_) {}

    switch (response.statusCode) {
      case 400:
        throw BadRequestException(body);
      case 401:
      case 403:
        throw UnauthorisedException(body);
      case 500:
      default:
        throw FetchDataException(
            'Error occurred while Communication with Server with StatusCode: ${response.statusCode}');
    }
  }
}

class CustomException implements Exception {
  final message;
  final prefix;

  CustomException([this.message, this.prefix]);

  @override
  String toString() {
    return "$prefix$message";
  }
}

class FetchDataException extends CustomException {
  FetchDataException([message])
      : super(message, 'Error During Communication: ');
}

class BadRequestException extends CustomException {
  BadRequestException([message]) : super(message, 'Invalid Request: ');
}

class UnauthorisedException extends CustomException {
  UnauthorisedException([message]) : super(message, 'Unauthorised: ');
}

class InvalidInputException extends CustomException {
  InvalidInputException([message]) : super(message, 'Invalid Input: ');
}

Map<String, String> get headers => {};
