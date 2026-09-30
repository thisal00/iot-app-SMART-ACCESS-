import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/database_service.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final dbService = context.read<DatabaseService>();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DEVICE INFO',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: StreamBuilder<DatabaseEvent>(
              stream: dbService.deviceStream,
              builder: (context, snapshot) {
                String name = 'Unknown';
                String status = 'UNKNOWN';
                String lastSeenStr = 'Unknown';

                if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
                  final deviceMap = Map<dynamic, dynamic>.from(
                      snapshot.data!.snapshot.value as Map);
                  name = deviceMap['name']?.toString() ?? 'Unknown';
                  status = deviceMap['status']?.toString().toUpperCase() ?? 'UNKNOWN';
                  
                  final lastSeen = deviceMap['lastSeen'];
                  if (lastSeen != null && lastSeen is int) {
                    final date = DateTime.fromMillisecondsSinceEpoch(lastSeen);
                    lastSeenStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
                  }
                }

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildInfoRow('Device ID', 'DEVICE001'),
                      const Divider(height: 32),
                      _buildInfoRow('Name', name),
                      const Divider(height: 32),
                      _buildInfoRow('Status', status, 
                        valueColor: status == 'ONLINE' ? Colors.green : Colors.red),
                      const Divider(height: 32),
                      _buildInfoRow('Last Seen', lastSeenStr),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'TEST / DEMO CONTROLS',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildActionBtn(
                    icon: Icons.fingerprint,
                    label: 'Fingerprint Granted',
                    color: Colors.green,
                    onPressed: () => _simulateEvent('fingerprint', 'granted', 'user001', 'Kamal', 1),
                  ),
                  const SizedBox(height: 12),
                  _buildActionBtn(
                    icon: Icons.fingerprint,
                    label: 'Fingerprint Denied',
                    color: Colors.red,
                    onPressed: () => _simulateEvent('fingerprint', 'denied', 'user002', 'Nimal', 2),
                  ),
                  const SizedBox(height: 12),
                  _buildActionBtn(
                    icon: Icons.dialpad,
                    label: 'PIN Granted',
                    color: Colors.green,
                    onPressed: () => _simulateEvent('pin', 'granted', 'user001', 'Kamal', null),
                  ),
                  const SizedBox(height: 12),
                  _buildActionBtn(
                    icon: Icons.dialpad,
                    label: 'PIN Denied',
                    color: Colors.red,
                    onPressed: () => _simulateEvent('pin', 'denied', 'unknown', 'Unknown', null),
                  ),
                  const Divider(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isProcessing ? null : () => _setDeviceStatus('online'),
                          child: const Text('Device Online'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isProcessing ? null : () => _setDeviceStatus('offline'),
                          child: const Text('Device Offline'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _seedData,
                    child: _isProcessing 
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Seed Initial Test Data'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({required IconData icon, required String label, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: color.withValues(alpha: 0.8)),
      label: Text(label, style: TextStyle(color: color.withValues(alpha: 0.9))),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
      ),
      onPressed: _isProcessing ? null : onPressed,
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87)),
        Text(
          value,
          style: TextStyle(color: valueColor ?? Colors.black54, fontWeight: valueColor != null ? FontWeight.bold : FontWeight.w500),
        ),
      ],
    );
  }

  Future<void> _simulateEvent(String method, String status, String userId, String userName, int? fingerId) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    
    try {
      await context.read<DatabaseService>().addAccessLog(
        deviceId: 'DEVICE001',
        userName: userName,
        userId: userId,
        method: method,
        status: status,
        fingerId: fingerId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Simulated $method $status'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _setDeviceStatus(String status) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    
    try {
      await context.read<DatabaseService>().setDeviceStatus('DEVICE001', status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Device set to $status'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
  
  Future<void> _seedData() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    
    try {
      final db = FirebaseDatabase.instance.ref();
      
      await db.child('devices/DEVICE001').set({
        'name': 'Smart Door 01',
        'status': 'online',
        'lastSeen': ServerValue.timestamp,
      });
      
      await db.child('accessUsers/user001').set({
        'name': 'Kamal',
        'fingerId': 1,
        'pinEnabled': true,
        'status': 'active',
      });
      
      await db.child('accessUsers/user002').set({
        'name': 'Nimal',
        'fingerId': 2,
        'pinEnabled': true,
        'status': 'active',
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Test data seeded'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
