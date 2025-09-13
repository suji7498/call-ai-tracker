import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CallAIApp());
}

class CallAIApp extends StatelessWidget {
  const CallAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CallAI Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Persistent storage class using SharedPreferences
class AppStorage {
  static const String _webhookUrlKey = 'webhook_url';
  static const String _trackingEnabledKey = 'tracking_enabled';
  static const String _backgroundServiceKey = 'background_service';
  static const String _autoStartKey = 'auto_start';
  static const String _webhookStatusKey = 'webhook_status';
  static const String _webhookSuccessKey = 'webhook_success';
  
  // Initialize and load stored values
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    print('🔧 Initializing AppStorage with saved values');
  }
  
  // Webhook URL
  static Future<String?> getWebhookUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_webhookUrlKey);
  }
  
  static Future<void> setWebhookUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webhookUrlKey, url);
    print('💾 Saved webhook URL: $url');
    await updateWebhookStatus();
  }
  
  // Tracking enabled
  static Future<bool> getTrackingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_trackingEnabledKey) ?? false;
  }
  
  static Future<void> setTrackingEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_trackingEnabledKey, enabled);
    print('💾 Saved tracking enabled: $enabled');
  }
  
  // Background service
  static Future<bool> getBackgroundService() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_backgroundServiceKey) ?? false;
  }
  
  static Future<void> setBackgroundService(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_backgroundServiceKey, enabled);
    print('💾 Saved background service: $enabled');
  }
  
  // Auto start
  static Future<bool> getAutoStart() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoStartKey) ?? false;
  }
  
  static Future<void> setAutoStart(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoStartKey, enabled);
    print('💾 Saved auto start: $enabled');
  }
  
  // Webhook status
  static Future<String> getWebhookStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_webhookStatusKey) ?? 'Not configured';
  }
  
  static Future<bool> getWebhookSuccess() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_webhookSuccessKey) ?? false;
  }
  
  static Future<void> setWebhookStatus(String status, bool success) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webhookStatusKey, status);
    await prefs.setBool(_webhookSuccessKey, success);
    print('💾 Saved webhook status: $status (success: $success)');
  }
  
  static Future<void> updateWebhookStatus() async {
    final url = await getWebhookUrl();
    if (url != null && url.isNotEmpty) {
      await setWebhookStatus('Configured and ready', true);
    } else {
      await setWebhookStatus('Not configured', false);
    }
  }
  
  // Get last detected number (placeholder for future implementation)
  static String getLastDetectedNumber() {
    return 'No unknown calls detected yet';
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  bool _trackingEnabled = false;
  bool _backgroundService = false;
  bool _autoStart = false;
  String _lastDetectedNumber = 'No unknown calls detected yet';
  String _webhookStatus = 'Not configured';
  bool _webhookSuccess = false;
  String? _webhookUrl;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final trackingEnabled = await AppStorage.getTrackingEnabled();
      final backgroundService = await AppStorage.getBackgroundService();
      final autoStart = await AppStorage.getAutoStart();
      final webhookStatus = await AppStorage.getWebhookStatus();
      final webhookSuccess = await AppStorage.getWebhookSuccess();
      final webhookUrl = await AppStorage.getWebhookUrl();
      
      setState(() {
        _trackingEnabled = trackingEnabled;
        _backgroundService = backgroundService;
        _autoStart = autoStart;
        _webhookStatus = webhookStatus;
        _webhookSuccess = webhookSuccess;
        _webhookUrl = webhookUrl;
        _lastDetectedNumber = AppStorage.getLastDetectedNumber();
        _isLoading = false;
      });
      
      print('🖼️ Dashboard loaded: tracking=$_trackingEnabled, background=$_backgroundService, webhook=$_webhookUrl');
    } catch (e) {
      print('⚠️ Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleTracking(bool value) async {
    setState(() => _trackingEnabled = value);
    await AppStorage.setTrackingEnabled(value);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? 'Call tracking enabled' : 'Call tracking disabled'
          ),
          backgroundColor: value ? Colors.green : Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CallAI Tracker'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              // Refresh the dashboard when returning from settings
              await _loadSettings();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrackingCard(),
            const SizedBox(height: 16),
            _buildLastDetectionCard(),
            const SizedBox(height: 16),
            _buildWebhookStatusCard(),
            const SizedBox(height: 16),
            _buildActionButtons(),
            const SizedBox(height: 16),
            _buildPermissionStatusCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingCard() {
    if (_isLoading) {
      return const Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tracking Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Switch(
                  value: _trackingEnabled,
                  onChanged: _toggleTracking,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _trackingEnabled ? 'Tracking Active' : 'Tracking Disabled',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _trackingEnabled ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastDetectionCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last Detection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _lastDetectedNumber,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              'Web demo - Real detection requires Android device',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebhookStatusCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Webhook Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _webhookSuccess ? Icons.check_circle : Icons.error,
                  color: _webhookSuccess ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _webhookStatus,
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (_webhookUrl != null && _webhookUrl!.isNotEmpty)
                        Text(
                          'URL: $_webhookUrl',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LogScreen()),
              );
            },
            icon: const Icon(Icons.list),
            label: const Text('View Log'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Permissions granted (Web demo)'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: const Icon(Icons.security),
            label: const Text('Permissions'),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionStatusCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Permission Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildPermissionRow('Phone', true),
            _buildPermissionRow('Contacts', true),
            const SizedBox(height: 8),
            const Text(
              'Note: This is a web demo. Real permissions are required on Android.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRow(String name, bool granted) {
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
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _webhookUrlController = TextEditingController();
  bool _isTesting = false;
  bool _isLoading = true;
  bool _trackingEnabled = false;
  bool _backgroundService = false;
  bool _autoStart = false;
  String? _webhookUrl;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final webhookUrl = await AppStorage.getWebhookUrl();
      final trackingEnabled = await AppStorage.getTrackingEnabled();
      final backgroundService = await AppStorage.getBackgroundService();
      final autoStart = await AppStorage.getAutoStart();
      
      setState(() {
        _webhookUrl = webhookUrl;
        _trackingEnabled = trackingEnabled;
        _backgroundService = backgroundService;
        _autoStart = autoStart;
        _isLoading = false;
      });
      
      // Load existing webhook URL into controller
      if (_webhookUrl != null && _webhookUrl!.isNotEmpty) {
        _webhookUrlController.text = _webhookUrl!;
      }
      
      print('⚙️ Settings loaded: webhook=$_webhookUrl, tracking=$_trackingEnabled');
    } catch (e) {
      print('⚠️ Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _webhookUrlController.dispose();
    super.dispose();
  }

  Future<void> _testWebhook() async {
    final url = _webhookUrlController.text.trim();
    
    if (url.isEmpty) {
      _showSnackBar('Please enter a webhook URL first', Colors.red);
      return;
    }
    
    if (!_isValidWebhookUrl(url)) {
      _showSnackBar('Please enter a valid webhook URL (http:// or https://)', Colors.red);
      return;
    }
    
    setState(() {
      _isTesting = true;
    });
    
    print('🚀 Testing webhook: $url'); // Debug log
    
    try {
      // Create test payload
      final payload = {
        'phone': '+1234567890',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'test': true,
        'source': 'CallAI-Tracker-WebDemo',
        'message': 'This is a test call from CallAI Tracker'
      };
      
      print('📤 Sending payload: ${jsonEncode(payload)}'); // Debug log
      
      // Send HTTP POST request
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'CallAI-Tracker/1.0-WebDemo',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 15));
      
      print('📨 Response status: ${response.statusCode}'); // Debug log
      print('📨 Response body: ${response.body}'); // Debug log
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responsePreview = response.body.length > 100 
            ? '${response.body.substring(0, 100)}...' 
            : response.body;
        
        AppStorage.setWebhookStatus('Last test: SUCCESS (HTTP ${response.statusCode})', true);
        
        _showSnackBar(
          '✅ Webhook test SUCCESSFUL!\n'
          'Status: HTTP ${response.statusCode}\n'
          'Response: $responsePreview',
          Colors.green
        );
      } else {
        AppStorage.setWebhookStatus('Last test: FAILED (HTTP ${response.statusCode})', false);
        
        _showSnackBar(
          '❌ Webhook test FAILED!\n'
          'Status: HTTP ${response.statusCode}\n'
          'Response: ${response.body}',
          Colors.red
        );
      }
    } catch (e) {
      print('💥 Webhook error: $e'); // Debug log
      
      AppStorage.setWebhookStatus('Last test: ERROR', false);
      
      String errorMessage = '❌ Webhook test FAILED:\n';
      if (e.toString().contains('TimeoutException')) {
        errorMessage += 'Request timeout (15s) - Server not responding';
      } else if (e.toString().contains('SocketException')) {
        errorMessage += 'Network error - Check URL and internet connection';
      } else if (e.toString().contains('CORS') || e.toString().contains('XMLHttpRequest')) {
        errorMessage += 'CORS error - Server needs to allow cross-origin requests';
      } else {
        errorMessage += 'Error: ${e.toString()}';
      }
      _showSnackBar(errorMessage, Colors.red);
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }
  
  bool _isValidWebhookUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && 
             (uri.scheme == 'http' || uri.scheme == 'https') && 
             uri.hasAuthority;
    } catch (e) {
      return false;
    }
  }
  
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 10,
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 8),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'CLOSE',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildWebhookConfigCard(),
            const SizedBox(height: 16),
            _buildAppSettingsCard(),
            const SizedBox(height: 16),
            _buildAboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildWebhookConfigCard() {
    return Card(
      elevation: 4,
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
                hintText: 'https://agent47.site/webhook-test/contact',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                helperText: 'Enter your n8n webhook URL or any HTTP endpoint',
                helperMaxLines: 2,
              ),
              keyboardType: TextInputType.url,
              maxLines: 2,
              minLines: 1,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final url = _webhookUrlController.text.trim();
                      if (url.isEmpty) {
                        _showSnackBar('Please enter a webhook URL', Colors.red);
                        return;
                      }
                      if (!_isValidWebhookUrl(url)) {
                        _showSnackBar('Please enter a valid webhook URL', Colors.red);
                        return;
                      }
                      
                      // Save the URL
                      await AppStorage.setWebhookUrl(url);
                      
                      // Update local state
                      setState(() {
                        _webhookUrl = url;
                      });
                      
                      _showSnackBar('✅ Webhook URL saved successfully!', Colors.green);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isTesting ? null : _testWebhook,
                    child: _isTesting 
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Testing...'),
                          ],
                        )
                      : const Text('🧪 Test'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📤 Test Payload Preview:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '''{
  \"phone\": \"+1234567890\",
  \"timestamp\": \"${DateTime.now().toUtc().toIso8601String()}\",
  \"test\": true,
  \"source\": \"CallAI-Tracker-WebDemo\",
  \"message\": \"This is a test call from CallAI Tracker\"
}''',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppSettingsCard() {
    if (_isLoading) {
      return const Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    
    return Card(
      elevation: 4,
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
              title: const Text('Enable Call Tracking'),
              subtitle: const Text('Monitor incoming calls from unknown numbers'),
              value: _trackingEnabled,
              onChanged: (value) async {
                setState(() => _trackingEnabled = value);
                await AppStorage.setTrackingEnabled(value);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value ? 'Call tracking enabled' : 'Call tracking disabled'
                      ),
                      backgroundColor: value ? Colors.green : Colors.orange,
                    ),
                  );
                }
              },
            ),
            SwitchListTile(
              title: const Text('Background Service'),
              subtitle: const Text('Keep monitoring calls when app is closed'),
              value: _backgroundService,
              onChanged: (value) async {
                setState(() => _backgroundService = value);
                await AppStorage.setBackgroundService(value);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value ? 'Background service enabled' : 'Background service disabled'
                      ),
                      backgroundColor: value ? Colors.green : Colors.orange,
                    ),
                  );
                }
              },
            ),
            SwitchListTile(
              title: const Text('Auto Start'),
              subtitle: const Text('Start tracking automatically when device boots'),
              value: _autoStart,
              onChanged: (value) async {
                setState(() => _autoStart = value);
                await AppStorage.setAutoStart(value);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value ? 'Auto start enabled' : 'Auto start disabled'
                      ),
                      backgroundColor: value ? Colors.green : Colors.orange,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      elevation: 4,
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
              'This web version has REAL webhook testing functionality!\n\n'
              '🔧 Debug: Check browser console (F12) for detailed logs',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Call Log'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '0',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const Text(
                            'Total Calls',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey[300],
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '0',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          const Text(
                            'Today',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone_disabled,
                      size: 96,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No unknown calls detected yet',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Real call logs will appear here on Android device',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}