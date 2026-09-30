import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/database_service.dart';
import '../models/access_log.dart';

import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = context.read<DatabaseService>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SMART ACCESS SYSTEM',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          
          StreamBuilder<DatabaseEvent>(
            stream: dbService.deviceStream,
            builder: (context, snapshot) {
              String status = 'UNKNOWN';
              if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
                final deviceMap = Map<dynamic, dynamic>.from(
                    snapshot.data!.snapshot.value as Map);
                status = deviceMap['status']?.toString().toUpperCase() ?? 'UNKNOWN';
              }
              
              return Row(
                children: [
                  const Text('DEVICE001', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Icon(
                    Icons.circle,
                    size: 16,
                    color: status == 'ONLINE' ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(status, style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          StreamBuilder<DatabaseEvent>(
            stream: dbService.logsStream,
            builder: (context, snapshot) {
              int total = 0;
              int granted = 0;
              int denied = 0;
              AccessLog? latestLog;

              if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
                final logsMap = Map<dynamic, dynamic>.from(
                    snapshot.data!.snapshot.value as Map);
                
                final List<AccessLog> logs = logsMap.entries.map((e) {
                  return AccessLog.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map));
                }).toList();
                
                logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
                
                total = logs.length;
                granted = logs.where((l) => l.status.toLowerCase() == 'granted').length;
                denied = logs.where((l) => l.status.toLowerCase() == 'denied').length;
                
                if (logs.isNotEmpty) {
                  latestLog = logs.first;
                }
              }

              return Column(
                children: [
                  StreamBuilder<DatabaseEvent>(
                    stream: dbService.usersStream,
                    builder: (context, userSnapshot) {
                      int totalUsers = 0;
                      int activeUsers = 0;
                      int inactiveUsers = 0;

                      if (userSnapshot.hasData && userSnapshot.data?.snapshot.value != null) {
                        final usersMap = Map<dynamic, dynamic>.from(userSnapshot.data!.snapshot.value as Map);
                        totalUsers = usersMap.length;
                        activeUsers = usersMap.values.where((v) => (v as Map)['status']?.toString().toLowerCase() == 'active').length;
                        inactiveUsers = usersMap.values.where((v) => (v as Map)['status']?.toString().toLowerCase() == 'inactive').length;
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  title: 'Total Users',
                                  value: totalUsers.toString(),
                                  icon: Icons.people,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: StatCard(
                                  title: 'Active Users',
                                  value: activeUsers.toString(),
                                  icon: Icons.how_to_reg,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: StatCard(
                                  title: 'Inactive',
                                  value: inactiveUsers.toString(),
                                  icon: Icons.person_remove,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total Access',
                          value: total.toString(),
                          icon: Icons.sync_alt,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Granted',
                          value: granted.toString(),
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatCard(
                          title: 'Denied',
                          value: denied.toString(),
                          icon: Icons.block,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  if (latestLog != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('Latest Event'),
                        subtitle: Text('${latestLog.userName} / ${latestLog.method} / ${latestLog.status.toUpperCase()}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
