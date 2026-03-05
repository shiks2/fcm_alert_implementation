import 'package:flutter/material.dart';
import 'package:flutter_notification_demo/models/alert.dart';
import 'package:flutter_notification_demo/services/alert_service.dart';
import 'package:flutter_notification_demo/services/push_notification_service.dart';
import 'package:flutter_notification_demo/services/alert_sync_service.dart';
import 'package:intl/intl.dart';

class AlertsPage extends StatefulWidget {
  final String userId;
  const AlertsPage({super.key, required this.userId});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final AlertService _alertService = AlertService();
  List<Alert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();

    // Listen for new notifications to update list in-place
    PushNotificationService.messageStream.listen((message) {
      debugPrint('AlertsPage received message: ${message.messageId}');
      if (mounted) {
        final newAlert = Alert.fromFcm(message.data);
        setState(() {
          // Insert at top and ensure no duplicates by ID
          if (!_alerts.any((a) => a.id == newAlert.id)) {
            _alerts.insert(0, newAlert);
          }
        });
        // Update the sync service baseline
        AlertSyncService().updateLastAlertTimestamp([newAlert]);
      }
    });
  }

  Future<void> _fetchAlerts() async {
    try {
      final alerts = await _alertService.fetchAlerts(widget.userId);
      if (mounted) {
        setState(() {
          _alerts = alerts;
          _isLoading = false;
        });
        // Update the sync service so we don't notify about these again
        AlertSyncService().updateLastAlertTimestamp(alerts);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching alerts: $e'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Color _getAlertColor(String type) {
    switch (type.toUpperCase()) {
      case 'CRITICAL':
        return Colors.red.shade100;
      case 'WARNING':
        return Colors.orange.shade100;
      default:
        return Colors.blue.shade100;
    }
  }

  IconData _getAlertIcon(String type) {
    switch (type.toUpperCase()) {
      case 'CRITICAL':
        return Icons.error_outline;
      case 'WARNING':
        return Icons.warning_amber;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchAlerts,
              child: _alerts.isEmpty
                  ? const Center(child: Text('No alerts found'))
                  : ListView.builder(
                      itemCount: _alerts.length,
                      itemBuilder: (context, index) {
                        final alert = _alerts[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          color: _getAlertColor(alert.alertType),
                          child: ListTile(
                            leading: Icon(_getAlertIcon(alert.alertType)),
                            title: Text(alert.message),
                            subtitle: Text(
                              DateFormat(
                                'yyyy-MM-dd HH:mm:ss',
                              ).format(alert.timestamp.toLocal()),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
