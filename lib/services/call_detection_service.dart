import 'package:telephony/telephony.dart';
import 'package:call_ai/services/contact_service.dart';
import 'package:call_ai/services/webhook_service.dart';
import 'package:call_ai/services/storage_service.dart';

class CallDetectionService {
  static final Telephony telephony = Telephony.instance;
  static bool _isInitialized = false;
  static bool _isTrackingEnabled = false;
  
  /// Initialize the call detection service
  static Future<bool> initialize() async {
    try {
      // Check if SMS permissions are available (used by telephony package)
      final bool? permissionsGranted = await telephony.requestPhoneAndSmsPermissions;
      
      if (permissionsGranted == true) {
        _isInitialized = true;
        return true;
      }
      return false;
    } catch (e) {
      print('Error initializing call detection service: $e');
      return false;
    }
  }
  
  /// Start call tracking
  static Future<bool> startTracking() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }
    
    try {
      _isTrackingEnabled = true;
      await StorageService.setTrackingEnabled(true);
      
      // Listen for incoming calls
      telephony.listenIncomingSms(
        onNewMessage: (SmsMessage message) {
          // This is a workaround - telephony package doesn't directly support call detection
          // We'll need to use platform channels for actual call detection
        },
        listenInBackground: true,
      );
      
      return true;
    } catch (e) {
      print('Error starting call tracking: $e');
      return false;
    }
  }
  
  /// Stop call tracking
  static Future<void> stopTracking() async {
    _isTrackingEnabled = false;
    await StorageService.setTrackingEnabled(false);
  }
  
  /// Check if tracking is enabled
  static bool isTrackingEnabled() {
    return _isTrackingEnabled;
  }
  
  /// Process incoming call (to be called from platform channel)
  static Future<void> handleIncomingCall(String phoneNumber) async {
    if (!_isTrackingEnabled) return;
    
    try {
      print('Processing incoming call from: $phoneNumber');
      
      // Clean the phone number
      final cleanNumber = _cleanPhoneNumber(phoneNumber);
      
      // Check if number is in contacts
      final isKnownContact = await ContactService.isNumberInContacts(cleanNumber);
      
      if (!isKnownContact) {
        print('Unknown number detected: $cleanNumber');
        
        // Save to local log
        await StorageService.saveUnknownCall(cleanNumber);
        
        // Send to webhook
        await WebhookService.sendUnknownCall(cleanNumber);
        
        // Update last detected number
        await StorageService.setLastDetectedNumber(cleanNumber);
      } else {
        print('Known contact calling: $cleanNumber');
      }
    } catch (e) {
      print('Error handling incoming call: $e');
    }
  }
  
  /// Clean phone number format
  static String _cleanPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return phoneNumber;
    
    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\\d+]'), '');
    
    // Handle country codes
    if (cleaned.startsWith('+1')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('1') && cleaned.length == 11) {
      cleaned = cleaned.substring(1);
    }
    
    return cleaned;
  }
  
  /// Get tracking status summary
  static Map<String, dynamic> getTrackingStatus() {
    return {
      'initialized': _isInitialized,
      'tracking_enabled': _isTrackingEnabled,
      'ready': _isInitialized && _isTrackingEnabled,
    };
  }
}