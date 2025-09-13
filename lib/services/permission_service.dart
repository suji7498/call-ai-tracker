import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PermissionService {
  static const String _permissionsGrantedKey = 'permissions_granted';
  
  static Future<void> initialize() async {
    // Initialize shared preferences and other services
    await SharedPreferences.getInstance();
  }
  
  /// Check if all required permissions are granted
  static Future<bool> areAllPermissionsGranted() async {
    final phonePermission = await Permission.phone.status;
    final contactsPermission = await Permission.contacts.status;
    
    return phonePermission.isGranted && contactsPermission.isGranted;
  }
  
  /// Request all required permissions
  static Future<Map<Permission, PermissionStatus>> requestAllPermissions() async {
    final permissions = [
      Permission.phone,
      Permission.contacts,
    ];
    
    return await permissions.request();
  }
  
  /// Request phone permission specifically
  static Future<PermissionStatus> requestPhonePermission() async {
    return await Permission.phone.request();
  }
  
  /// Request contacts permission specifically
  static Future<PermissionStatus> requestContactsPermission() async {
    return await Permission.contacts.request();
  }
  
  /// Check phone permission status
  static Future<PermissionStatus> getPhonePermissionStatus() async {
    return await Permission.phone.status;
  }
  
  /// Check contacts permission status
  static Future<PermissionStatus> getContactsPermissionStatus() async {
    return await Permission.contacts.status;
  }
  
  /// Open app settings
  static Future<bool> openAppSettings() async {
    return await openAppSettings();
  }
  
  /// Get permission status summary
  static Future<Map<String, bool>> getPermissionStatusSummary() async {
    final phoneStatus = await Permission.phone.status;
    final contactsStatus = await Permission.contacts.status;
    
    return {
      'phone': phoneStatus.isGranted,
      'contacts': contactsStatus.isGranted,
      'all_granted': phoneStatus.isGranted && contactsStatus.isGranted,
    };
  }
  
  /// Save permission status to preferences
  static Future<void> savePermissionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final allGranted = await areAllPermissionsGranted();
    await prefs.setBool(_permissionsGrantedKey, allGranted);
  }
  
  /// Check if permissions were previously granted
  static Future<bool> werePermissionsPreviouslyGranted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_permissionsGrantedKey) ?? false;
  }
}