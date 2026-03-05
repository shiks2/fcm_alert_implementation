import 'package:flutter_notification_demo/models/alert.dart';
import 'package:flutter_notification_demo/services/alert_service.dart';
import 'package:flutter_notification_demo/services/push_notification_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AlertSyncService {
  static final AlertSyncService _instance = AlertSyncService._internal();

  factory AlertSyncService() {
    return _instance;
  }

  AlertSyncService._internal();

  final AlertService _alertService = AlertService();
  final PushNotificationService _pushNotificationService =
      PushNotificationService();
  String? _userId;
  bool _isSyncing = false;

  void initialize(String userId) {
    _userId = userId;
    // Monitor connectivity changes
    Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) {
      // If any of the results is not none, we have connection
      if (result.any((r) => r != ConnectivityResult.none)) {
        debugPrint("Connectivity restored. Syncing alerts...");
        syncAlerts();
      }
    });
  }

  Future<void> syncAlerts() async {
    if (_userId == null || _isSyncing) return;

    _isSyncing = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? lastAlertTimeStr = prefs.getString('last_alert_timestamp');
      DateTime? lastAlertTime;
      if (lastAlertTimeStr != null) {
        lastAlertTime = DateTime.parse(lastAlertTimeStr);
      }

      // Fetch all alerts (or improved backend API to fetch since timestamp)
      // Since fetchAlerts gets all, we filter client-side for now.
      List<Alert> allAlerts = await _alertService.fetchAlerts(_userId!);

      // Filter for new alerts
      List<Alert> newAlerts = [];
      if (lastAlertTime != null) {
        newAlerts = allAlerts
            .where((a) => a.timestamp.isAfter(lastAlertTime!))
            .toList();
      } else {
        // First run or no previous timestamp.
        // Maybe don't flood everything if it's the very first run ever?
        // But the requirement is "floods of notification".
        // Let's assume we want all unread or recent if we have no history.
        // For safety, let's just take the last 20 if logic is ambiguous,
        // but user asked for "floods", so let's give them all *that we missed*.

        // If we truly have NO history, we might just show the latest one or similar.
        // But if the user was offline, they missed *recent* ones.
        // Let's assume the app was running before? Or we just persist state.

        // If lastAlertTime is null, it means we haven't synced before.
        // We probably shouldn't show EVERYTHING from history.
        // Let's set the timestamp to now - 24 hours or just skip notification for this first sync
        // and just update timestamp.

        // HOWEVER, if the user was offline, they want to see what happened.
        // Let's just create a baseline if it's null.
        if (allAlerts.isNotEmpty) {
          // Save the most recent one as the baseline for NEXT time?
          // Or show all?
          // Let's show all for now as per "floods" request, but maybe limit to reasonable count (e.g. 50).
          newAlerts = allAlerts;
        }
      }

      // Sort by timestamp ascending to notify in order
      newAlerts.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      for (var alert in newAlerts) {
        // Show notification
        await _pushNotificationService.showLocalNotification(
          id: alert.timestamp.millisecondsSinceEpoch ~/ 1000,
          title: 'New Alert: ${alert.alertType}',
          body: alert.message,
        );
        // Small delay to ensure order?
        await Future.delayed(const Duration(milliseconds: 200));
      }

      // Update last timestamp
      if (allAlerts.isNotEmpty) {
        // Get the latest one
        allAlerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        await prefs.setString(
          'last_alert_timestamp',
          allAlerts.first.timestamp.toIso8601String(),
        );
      }
    } catch (e) {
      debugPrint("Error syncing alerts: $e");
    } finally {
      _isSyncing = false;
    }
  }

  // Call this when app is opened or alerts are fetched manually to update the baseline
  Future<void> updateLastAlertTimestamp(List<Alert> alerts) async {
    if (alerts.isEmpty) return;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Assume alerts are sorted or find max
    // Alerts from service are usually sorted desc.
    // Let's consistently handle this.

    DateTime maxTime = alerts.first.timestamp;
    for (var a in alerts) {
      if (a.timestamp.isAfter(maxTime)) maxTime = a.timestamp;
    }

    String? storedTimeStr = prefs.getString('last_alert_timestamp');
    if (storedTimeStr != null) {
      DateTime storedTime = DateTime.parse(storedTimeStr);
      if (maxTime.isAfter(storedTime)) {
        await prefs.setString(
          'last_alert_timestamp',
          maxTime.toIso8601String(),
        );
      }
    } else {
      await prefs.setString('last_alert_timestamp', maxTime.toIso8601String());
    }
  }
}
