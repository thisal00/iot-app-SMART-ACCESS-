import 'package:flutter/material.dart';
import '../models/access_log.dart';
import 'status_badge.dart';

class LogTile extends StatelessWidget {
  final AccessLog log;

  const LogTile({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.fromMillisecondsSinceEpoch(log.timestamp);
    final timeString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blueGrey.shade100,
        child: Icon(
          log.method == 'fingerprint' ? Icons.fingerprint : Icons.dialpad,
          color: Colors.blueGrey,
        ),
      ),
      title: Text(log.userName.isNotEmpty ? log.userName : 'Unknown User'),
      subtitle: Text('$timeString • ${log.method}'),
      trailing: StatusBadge(status: log.status),
    );
  }
}
