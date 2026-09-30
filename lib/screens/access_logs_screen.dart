import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/database_service.dart';
import '../models/access_log.dart';
import '../widgets/log_tile.dart';

class AccessLogsScreen extends StatelessWidget {
  const AccessLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = context.read<DatabaseService>();

    return StreamBuilder<DatabaseEvent>(
      stream: dbService.logsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
          return const Center(child: Text('No access logs found.'));
        }

        final logsMap = Map<dynamic, dynamic>.from(
            snapshot.data!.snapshot.value as Map);
            
        final List<AccessLog> logs = logsMap.entries.map((e) {
          return AccessLog.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map));
        }).toList();

        // Sort by timestamp descending
        logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        return ListView.separated(
          padding: const EdgeInsets.all(8.0),
          itemCount: logs.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            return LogTile(log: logs[index]);
          },
        );
      },
    );
  }
}
