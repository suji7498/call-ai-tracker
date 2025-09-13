import 'package:contacts_service/contacts_service.dart';
import 'package:permission_handler/permission_handler.dart';

class ContactService {
  /// Check if a phone number exists in contacts
  static Future<bool> isNumberInContacts(String phoneNumber) async {
    try {
      // Check contacts permission
      final permission = await Permission.contacts.status;
      if (!permission.isGranted) {
        print('Contacts permission not granted');
        return false;
      }
      
      // Get all contacts
      final contacts = await ContactsService.getContacts();
      
      // Clean the input number for comparison
      final cleanInputNumber = _cleanPhoneNumber(phoneNumber);
      
      // Search through contacts
      for (final contact in contacts) {
        if (contact.phones != null) {
          for (final phone in contact.phones!) {
            final cleanContactNumber = _cleanPhoneNumber(phone.value ?? '');
            
            // Check for exact match
            if (cleanInputNumber == cleanContactNumber) {
              return true;
            }
            
            // Check for partial match (last 10 digits)
            if (cleanInputNumber.length >= 10 && cleanContactNumber.length >= 10) {
              final inputLast10 = cleanInputNumber.substring(cleanInputNumber.length - 10);
              final contactLast10 = cleanContactNumber.substring(cleanContactNumber.length - 10);
              
              if (inputLast10 == contactLast10) {
                return true;
              }
            }
          }
        }
      }
      
      return false;
    } catch (e) {
      print('Error checking contacts: $e');
      return false;
    }
  }
  
  /// Get contact name for a phone number
  static Future<String?> getContactName(String phoneNumber) async {
    try {
      final permission = await Permission.contacts.status;
      if (!permission.isGranted) return null;
      
      final contacts = await ContactsService.getContacts();
      final cleanInputNumber = _cleanPhoneNumber(phoneNumber);
      
      for (final contact in contacts) {
        if (contact.phones != null) {
          for (final phone in contact.phones!) {
            final cleanContactNumber = _cleanPhoneNumber(phone.value ?? '');
            
            if (cleanInputNumber == cleanContactNumber || 
                (cleanInputNumber.length >= 10 && cleanContactNumber.length >= 10 &&
                 cleanInputNumber.substring(cleanInputNumber.length - 10) == 
                 cleanContactNumber.substring(cleanContactNumber.length - 10))) {
              return contact.displayName;
            }
          }
        }
      }
      
      return null;
    } catch (e) {
      print('Error getting contact name: $e');
      return null;
    }
  }
  
  /// Clean phone number by removing formatting
  static String _cleanPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return phoneNumber;
    
    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\\d+]'), '');
    
    // Remove leading + or country codes
    if (cleaned.startsWith('+1')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('1') && cleaned.length == 11) {
      cleaned = cleaned.substring(1);
    }
    
    return cleaned;
  }
  
  /// Get total number of contacts
  static Future<int> getContactCount() async {
    try {
      final permission = await Permission.contacts.status;
      if (!permission.isGranted) return 0;
      
      final contacts = await ContactsService.getContacts();
      return contacts.length;
    } catch (e) {
      print('Error getting contact count: $e');
      return 0;
    }
  }
}