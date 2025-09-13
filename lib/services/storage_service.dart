import 'package:shared_preferences/shared_preferences.dart';
import 'package:call_ai/models/call_log_entry.dart';
import 'dart:convert';

class StorageService {
  static const String _trackingEnabledKey = 'tracking_enabled';
  static const String _webhookUrlKey = 'webhook_url';
  static const String _lastDetectedNumberKey = 'last_detected_number';
  static const String _lastDetectedTimeKey = 'last_detected_time';
  static const String _callLogsKey = 'call_logs';
  static const String _webhookStatusKey = 'webhook_status';
  
  /// Set tracking enabled/disabled
  static Future<void> setTrackingEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_trackingEnabledKey, enabled);
  }
  
  /// Get tracking enabled status
  static Future<bool> isTrackingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_trackingEnabledKey) ?? false;
  }
  
  /// Set webhook URL
  static Future<void> setWebhookUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webhookUrlKey, url);
  }
  
  /// Get webhook URL
  static Future<String> getWebhookUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_webhookUrlKey) ?? '';
  }
  
  /// Set last detected number
  static Future<void> setLastDetectedNumber(String number) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastDetectedNumberKey, number);
    await prefs.setInt(_lastDetectedTimeKey, DateTime.now().millisecondsSinceEpoch);
  }
  
  /// Get last detected number
  static Future<String> getLastDetectedNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastDetectedNumberKey) ?? '';
  }
  
  /// Get last detected time
  static Future<DateTime?> getLastDetectedTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_lastDetectedTimeKey);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }
  
  /// Save unknown call to log
  static Future<void> saveUnknownCall(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing logs
    final logsJson = prefs.getStringList(_callLogsKey) ?? [];
    
    // Create new log entry
    final logEntry = CallLogEntry(
      phoneNumber: phoneNumber,
      timestamp: DateTime.now(),
      webhookSent: false,
    );
    
    // Add to logs
    logsJson.insert(0, jsonEncode(logEntry.toJson()));
    
    // Keep only last 100 entries
    if (logsJson.length > 100) {
      logsJson.removeRange(100, logsJson.length);
    }
    
    await prefs.setStringList(_callLogsKey, logsJson);
  }
  
  /// Get call logs
  static Future<List<CallLogEntry>> getCallLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getStringList(_callLogsKey) ?? [];
    
    return logsJson.map((jsonStr) {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return CallLogEntry.fromJson(json);
    }).toList();
  }
  
  /// Update webhook sent status for a call log entry
  static Future<void> updateWebhookSentStatus(String phoneNumber, DateTime timestamp, bool sent) async {
    final logs = await getCallLogs();
    final updatedLogs = logs.map((log) {
      if (log.phoneNumber == phoneNumber && 
          log.timestamp.millisecondsSinceEpoch == timestamp.millisecondsSinceEpoch) {
        return CallLogEntry(
          phoneNumber: log.phoneNumber,
          timestamp: log.timestamp,
          webhookSent: sent,
        );
      }
      return log;
    }).toList();
    
    // Save updated logs
    final prefs = await SharedPreferences.getInstance();
    final logsJson = updatedLogs.map((log) => jsonEncode(log.toJson())).toList();
    await prefs.setStringList(_callLogsKey, logsJson);
  }
  
  /// Clear all call logs
  static Future<void> clearCallLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_callLogsKey);
  }
  
  /// Set webhook status
  static Future<void> setWebhookStatus(String status, bool success) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webhookStatusKey, status);
    await prefs.setBool('${_webhookStatusKey}_success', success);
    await prefs.setInt('${_webhookStatusKey}_time', DateTime.now().millisecondsSinceEpoch);
  }
  
  /// Get webhook status
  static Future<Map<String, dynamic>> getWebhookStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final status = prefs.getString(_webhookStatusKey) ?? 'Not configured';
    final success = prefs.getBool('${_webhookStatusKey}_success') ?? false;
    final timestamp = prefs.getInt('${_webhookStatusKey}_time');
    
    return {
      'status': status,
      'success': success,
      'timestamp': timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null,
    };
  }
  
  /// Get call statistics
  static Future<Map<String, int>> getCallStatistics() async {
    final logs = await getCallLogs();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final todayLogs = logs.where((log) {
      final logDate = DateTime(log.timestamp.year, log.timestamp.month, log.timestamp.day);
      return logDate.isAtSameMomentAs(today);
    }).length;
    
    return {
      'total': logs.length,
      'today': todayLogs,
    };
  }
}