import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/database_service.dart';
import '../models/app_profile.dart';
import '../widgets/status_badge.dart';
import '../models/access_log.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.read<AppProfile>();
    final dbService = context.read<DatabaseService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMART ACCESS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${profile.name.split(' ').first}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<DatabaseEvent>(
              stream: dbService.deviceStream,
              builder: (context, snapshot) {
                String status = 'OFFLINE';
                if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
                  final data = Map<dynamic, dynamic>.from(
                      snapshot.data!.snapshot.value as Map);
                  status = data['status'] ?? 'OFFLINE';
                }
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.device_hub, size: 32),
                    title: const Text('Smart Door 01'),
                    subtitle: const Text('DEVICE001'),
                    trailing: StatusBadge(
                      status: status,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'My Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            StreamBuilder<DatabaseEvent>(
              stream: dbService.logsStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = Map<dynamic, dynamic>.from(
                    snapshot.data!.snapshot.value as Map);
                final logs = data.entries.map((e) {
                  return AccessLog.fromMap(
                      e.key.toString(), Map<dynamic, dynamic>.from(e.value));
                }).where((log) => log.userId == profile.uid).toList(); // Filter by own UID

                logs.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Newest first

                return Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              Text(
                                '${logs.length}',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              const Text('My Activity'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              Text(
                                logs.isNotEmpty ? _formatTime(logs.first.timestamp) : '--:--',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              const Text('Last Access'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    
    final timeString = '$hour:$minute $period';
    return isToday ? 'Today\n$timeString' : '${date.day}/${date.month}\n$timeString';
  }
}
