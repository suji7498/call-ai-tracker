import 'package:flutter/material.dart';
import 'package:call_ai/services/storage_service.dart';
import 'package:call_ai/services/webhook_service.dart';
import 'package:call_ai/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _webhookUrlController = TextEditingController();
  bool _isBackgroundServiceEnabled = false;
  bool _isAutoStartEnabled = false;
  bool _isLoading = true;
  Map<String, bool> _permissionStatus = {};

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _webhookUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final webhookUrl = await StorageService.getWebhookUrl();
      final trackingEnabled = await StorageService.isTrackingEnabled();
      final permissionStatus = await PermissionService.getPermissionStatusSummary();
      
      setState(() {
        _webhookUrlController.text = webhookUrl;
        _isBackgroundServiceEnabled = trackingEnabled;
        _isAutoStartEnabled = trackingEnabled; // Simplified for now
        _permissionStatus = permissionStatus;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveWebhookUrl() async {
    final url = _webhookUrlController.text.trim();
    
    if (url.isEmpty) {
      _showSnackBar('Please enter a webhook URL', Colors.red);
      return;
    }
    
    if (!WebhookService.isValidWebhookUrl(url)) {
      _showSnackBar('Please enter a valid webhook URL', Colors.red);
      return;
    }
    
    await StorageService.setWebhookUrl(url);
    _showSnackBar('Webhook URL saved successfully', Colors.green);
  }

  Future<void> _testWebhook() async {
    final url = _webhookUrlController.text.trim();
    
    if (url.isEmpty) {
      _showSnackBar('Please enter a webhook URL first', Colors.red);
      return;
    }
    
    if (!WebhookService.isValidWebhookUrl(url)) {
      _showSnackBar('Please enter a valid webhook URL', Colors.red);
      return;
    }
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Testing webhook...'),
          ],
        ),
      ),
    );
    
    try {
      final result = await WebhookService.testWebhook(url);
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        final success = result['success'] as bool;
        final message = result['message'] as String;
        
        _showSnackBar(message, success ? Colors.green : Colors.red);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        _showSnackBar('Test failed: ${e.toString()}', Colors.red);
      }
    }
  }

  Future<void> _requestAllPermissions() async {
    final results = await PermissionService.requestAllPermissions();
    await _loadSettings();
    
    bool allGranted = true;
    for (var status in results.values) {
      if (status != PermissionStatus.granted) {
        allGranted = false;
        break;
      }
    }
    
    if (allGranted) {
      _showSnackBar('All permissions granted', Colors.green);
    } else {
      _showSnackBar('Some permissions were denied', Colors.orange);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWebhookConfigCard(),
            const SizedBox(height: 16),
            _buildAppSettingsCard(),
            const SizedBox(height: 16),
            _buildPermissionsCard(),
            const SizedBox(height: 16),
            _buildAboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildWebhookConfigCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Webhook Configuration',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Enter your n8n webhook URL:',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _webhookUrlController,
              decoration: const InputDecoration(
                hintText: 'https://your-n8n-instance.com/webhook/...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveWebhookUrl,
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _testWebhook,
                    child: const Text('Test'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Enable Background Service'),
              subtitle: const Text('Keep monitoring calls in the background'),
              value: _isBackgroundServiceEnabled,
              onChanged: (value) {
                setState(() => _isBackgroundServiceEnabled = value);
                StorageService.setTrackingEnabled(value);
              },
            ),
            SwitchListTile(
              title: const Text('Auto-start after boot'),
              subtitle: const Text('Automatically start monitoring after device restart'),
              value: _isAutoStartEnabled,
              onChanged: (value) {
                setState(() => _isAutoStartEnabled = value);
                // TODO: Implement auto-start functionality
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsCard() {
    final phonePermission = _permissionStatus['phone'] ?? false;
    final contactsPermission = _permissionStatus['contacts'] ?? false;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Permissions & Battery',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _requestAllPermissions,
              icon: const Icon(Icons.security),
              label: const Text('Request All Permissions'),
            ),
            const SizedBox(height: 12),
            _buildPermissionStatus('Phone', phonePermission),
            _buildPermissionStatus('Contacts', contactsPermission),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionStatus(String name, bool granted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            '$name: ${granted ? 'Granted' : 'Denied'}',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'About',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'CallAI Tracker v1.0\n\n'
              'Detects incoming calls from unknown numbers and sends them to your configured webhook.\n\n'
              'For support or questions, please contact the developer.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}