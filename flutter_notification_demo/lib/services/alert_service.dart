import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_notification_demo/models/alert.dart';

class AlertService {
  // Reuse logic for backend URL
  String get backendUrl {
    if (kIsWeb) return 'http://localhost:5000';
    //return 'http://192.168.11.135:5000';
        return 'https://6dd5-2405-201-2020-61-b417-2aa6-2609-cd0f.ngrok-free.app';

  }

  Future<List<Alert>> fetchAlerts(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$backendUrl/alerts/user/$userId'),
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        List<Alert> alerts = body
            .map((dynamic item) => Alert.fromJson(item))
            .toList();
        // Sort by timestamp descending
        alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return alerts;
      } else {
        throw Exception('Failed to load alerts');
      }
    } catch (e) {
      print('Error fetching alerts: $e');
      throw Exception('Error fetching alerts: $e');
    }
  }
}
