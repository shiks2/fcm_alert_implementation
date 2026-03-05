class Alert {
  final String id;
  final String alertType;
  final String message;
  final DateTime timestamp;
  final bool read;

  Alert({
    required this.id,
    required this.alertType,
    required this.message,
    required this.timestamp,
    this.read = false,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['_id'] ?? '',
      alertType: json['alertType'] ?? 'INFO',
      message: json['message'] ?? '',
      timestamp: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  factory Alert.fromFcm(Map<String, dynamic> data) {
    return Alert(
      id: data['alertId'] ?? '',
      alertType: data['alertType'] ?? 'INFO',
      message: data['message'] ?? '',
      timestamp: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }
}
