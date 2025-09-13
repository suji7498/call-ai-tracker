class CallLogEntry {
  final String phoneNumber;
  final DateTime timestamp;
  final bool webhookSent;
  
  CallLogEntry({
    required this.phoneNumber,
    required this.timestamp,
    required this.webhookSent,
  });
  
  /// Create from JSON
  factory CallLogEntry.fromJson(Map<String, dynamic> json) {
    return CallLogEntry(
      phoneNumber: json['phoneNumber'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      webhookSent: json['webhookSent'] as bool,
    );
  }
  
  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'webhookSent': webhookSent,
    };
  }
  
  /// Create a copy with updated values
  CallLogEntry copyWith({
    String? phoneNumber,
    DateTime? timestamp,
    bool? webhookSent,
  }) {
    return CallLogEntry(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      timestamp: timestamp ?? this.timestamp,
      webhookSent: webhookSent ?? this.webhookSent,
    );
  }
  
  @override
  String toString() {
    return 'CallLogEntry(phoneNumber: $phoneNumber, timestamp: $timestamp, webhookSent: $webhookSent)';
  }
}