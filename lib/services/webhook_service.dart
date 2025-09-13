import 'package:http/http.dart' as http;
import 'package:call_ai/services/storage_service.dart';
import 'dart:convert';

class WebhookService {
  /// Send unknown call data to webhook
  static Future<bool> sendUnknownCall(String phoneNumber) async {
    try {
      final webhookUrl = await StorageService.getWebhookUrl();
      
      if (webhookUrl.isEmpty) {
        await StorageService.setWebhookStatus('No webhook URL configured', false);
        return false;
      }
      
      // Create payload
      final payload = {
        'phone': phoneNumber,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };
      
      // Send HTTP POST request
      final response = await http.post(
        Uri.parse(webhookUrl),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'CallAI-Tracker/1.0',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        await StorageService.setWebhookStatus('Success (HTTP ${response.statusCode})', true);
        print('Webhook sent successfully: ${response.statusCode}');
        return true;
      } else {
        await StorageService.setWebhookStatus('Failed (HTTP ${response.statusCode})', false);
        print('Webhook failed: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      final errorMessage = 'Error: ${e.toString()}';
      await StorageService.setWebhookStatus(errorMessage, false);
      print('Webhook error: $e');
      return false;
    }
  }
  
  /// Test webhook with sample data
  static Future<Map<String, dynamic>> testWebhook(String webhookUrl) async {
    try {
      // Create test payload
      final payload = {
        'phone': '+1234567890',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'test': true,
      };
      
      // Send HTTP POST request
      final response = await http.post(
        Uri.parse(webhookUrl),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'CallAI-Tracker/1.0-Test',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': 'Test successful (HTTP ${response.statusCode})',
          'statusCode': response.statusCode,
        };
      } else {
        return {
          'success': false,
          'message': 'Test failed (HTTP ${response.statusCode})',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Test failed: ${e.toString()}',
        'statusCode': 0,
      };
    }
  }
  
  /// Validate webhook URL format
  static bool isValidWebhookUrl(String url) {
    if (url.isEmpty) return false;
    
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https') && uri.hasAuthority;
    } catch (e) {
      return false;
    }
  }
  
  /// Get webhook configuration status
  static Future<Map<String, dynamic>> getWebhookConfigStatus() async {
    final webhookUrl = await StorageService.getWebhookUrl();
    final isConfigured = webhookUrl.isNotEmpty;
    final isValid = isValidWebhookUrl(webhookUrl);
    
    return {
      'configured': isConfigured,
      'valid': isValid,
      'url': webhookUrl,
      'ready': isConfigured && isValid,
    };
  }
}