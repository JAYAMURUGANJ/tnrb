import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart'; // For connectivity check
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:tnrb/utils/constant.dart';

import '../model/visitor.dart';

// Function to check internet connectivity
Future<bool> isConnectedToInternet() async {
  var connectivityResult = await (Connectivity().checkConnectivity());
  return connectivityResult != ConnectivityResult.none;
}

Future<bool> sendDataToAPI(BuildContext context, List<Visitor> visitors) async {
  // Check if device is connected to the internet
  if (!await isConnectedToInternet()) {
    // Show SnackBar if there's no internet connection
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No internet connection')));
    }
    return false; // Return false if no internet connection
  }

  var headers = {
    'Content-Type': 'application/json',
    'Cookie':
        'PHPSESSID=obfnliq4c47tdsr2or44qtu2gh', // Replace with your session ID
  };

  var data = json.encode(visitors.map((visitor) => visitor.toJson()).toList());

  debugPrint(data);

  var dio = Dio(
    BaseOptions(
      connectTimeout: Duration(seconds: 10), // Increased timeout to 10 seconds
      receiveTimeout: Duration(seconds: 10), // Increased timeout to 10 seconds
    ),
  );

  try {
    var response = await dio.post(
      Api.url,
      data: data,
      options: Options(headers: headers),
    );

    if (response.statusCode == 200) {
      var responseData = response.data;
      if (responseData != null && responseData['status'] == 'success') {
        debugPrint('Data saved successfully: ${json.encode(responseData)}');
        return true; // API save success
      } else {
        debugPrint('Error: ${responseData?['message']}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${responseData?['message']}')),
          );
        }
        return false; // API save failed
      }
    } else {
      debugPrint('Server error: ${response.statusMessage}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusMessage}')),
        );
      }
      return false; // API save failed due to server error
    }
  } catch (e) {
    debugPrint('Error: $e');

    // Check if it's a DioException with SocketException (Failed host lookup)
    if (e is DioException && e.error is SocketException) {
      // Show SnackBar for network error (host lookup failure)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to connect. Please check your network connection.',
            ),
          ),
        );
      }
    } else {
      // Generic error handling for other exceptions
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }

    return false; // API save failed due to exception
  }
}

Future<Map<String, dynamic>?> fetchVisitorDetails(
  String uniqueId,
  BuildContext context,
) async {
  if (!await isConnectedToInternet()) {
    debugPrint('No internet connection');
    if (context.mounted) {
      // Show SnackBar if there's no internet connection
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No internet connection')));
    }
    return null;
  }

  final dio = Dio();
  const url = 'https://lnxstgweb.tn.gov.in/tnrb_visitmgmt/api/get_details.php';

  try {
    final response = await dio.post(
      url,
      data: jsonEncode({'unique_id': uniqueId}),
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
    if (response.statusCode == 200 && response.data['status'] == 'success') {
      return response.data;
    }
    return null;
  } catch (e) {
    debugPrint('❌ Error fetching visitor details: $e');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to fetch visitor details. Please check your network connection.',
          ),
        ),
      );
    }
    return null;
  }
}
