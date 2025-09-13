import 'package:flutter/material.dart';
import 'package:call_ai/services/call_detection_service.dart';
import 'package:call_ai/services/permission_service.dart';
import 'package:call_ai/services/storage_service.dart';
import 'package:call_ai/services/webhook_service.dart';
import 'package:call_ai/screens/settings_screen.dart';
import 'package:call_ai/screens/log_screen.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isTrackingEnabled = false;
  String _lastDetectedNumber = '';
  DateTime? _lastDetectedTime;
  Map<String, dynamic> _webhookStatus = {};
  Map<String, bool> _permissionStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    
    try {
      final trackingEnabled = await StorageService.isTrackingEnabled();
      final lastNumber = await StorageService.getLastDetectedNumber();
      final lastTime = await StorageService.getLastDetectedTime();
      final webhookStatus = await StorageService.getWebhookStatus();
      final permissionStatus = await PermissionService.getPermissionStatusSummary();
      
      setState(() {
        _isTrackingEnabled = trackingEnabled;
        _lastDetectedNumber = lastNumber;
        _lastDetectedTime = lastTime;
        _webhookStatus = webhookStatus;
        _permissionStatus = permissionStatus;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleTracking(bool enabled) async {
    try {
      if (enabled) {
        // Check permissions first
        final permissionsGranted = await PermissionService.areAllPermissionsGranted();
        if (!permissionsGranted) {
          _showPermissionDialog();
          return;
        }
        
        // Start tracking
        final success = await CallDetectionService.startTracking();
        if (success) {
          setState(() => _isTrackingEnabled = true);
          _showSnackBar('Call tracking started', Colors.green);
        } else {
          _showSnackBar('Failed to start tracking', Colors.red);
        }
      } else {
        // Stop tracking
        await CallDetectionService.stopTracking();
        setState(() => _isTrackingEnabled = false);
        _showSnackBar('Call tracking stopped', Colors.orange);
      }
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', Colors.red);
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissions Required'),
        content: const Text(
          'CallAI needs Phone and Contacts permissions to detect unknown calls. '
          'Please grant these permissions to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _requestPermissions();
            },
            child: const Text('Grant Permissions'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestPermissions() async {
    final results = await PermissionService.requestAllPermissions();
    await _loadDashboardData();
    
    if (results.values.every((status) => status == PermissionStatus.granted)) {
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
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('CallAI Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              _loadDashboardData();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
      ),
    );
  }

  Widget _buildTrackingCard() {
    return Card(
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
                  value: _isTrackingEnabled,
                  onChanged: _toggleTracking,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isTrackingEnabled ? 'Tracking Active' : 'Tracking Disabled',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isTrackingEnabled ? Colors.green : Colors.grey,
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
              _lastDetectedNumber.isEmpty 
                  ? 'No unknown calls detected yet'
                  : _lastDetectedNumber,
              style: const TextStyle(fontSize: 16),
            ),
            if (_lastDetectedTime != null)
              Text(
                DateFormat('MMM d, y • h:mm a').format(_lastDetectedTime!),
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebhookStatusCard() {
    final status = _webhookStatus['status'] as String? ?? 'Not configured';
    final success = _webhookStatus['success'] as bool? ?? false;
    
    return Card(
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
                  success ? Icons.check_circle : Icons.error,
                  color: success ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    style: const TextStyle(fontSize: 16),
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
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LogScreen()),
              );
            },
            icon: const Icon(Icons.list),
            label: const Text('View Log'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _requestPermissions,
            icon: const Icon(Icons.security),
            label: const Text('Permissions'),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionStatusCard() {
    final phonePermission = _permissionStatus['phone'] ?? false;
    final contactsPermission = _permissionStatus['contacts'] ?? false;
    
    return Card(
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
            _buildPermissionRow('Phone', phonePermission),
            _buildPermissionRow('Contacts', contactsPermission),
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