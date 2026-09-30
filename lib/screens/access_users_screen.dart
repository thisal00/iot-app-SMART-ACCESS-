import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/database_service.dart';
import '../models/access_user.dart';
import '../widgets/status_badge.dart';

class AccessUsersScreen extends StatelessWidget {
  const AccessUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = context.read<DatabaseService>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<DatabaseEvent>(
        stream: dbService.usersStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: Text('No users found.'));
          }

          final usersMap = Map<dynamic, dynamic>.from(
              snapshot.data!.snapshot.value as Map);
              
          final List<AccessUser> users = usersMap.entries.map((e) {
            return AccessUser.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map));
          }).toList();

          // Sort by name
          users.sort((a, b) => a.name.compareTo(b.name));

          return ListView.builder(
            padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0, bottom: 80.0),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final bool isActive = user.status.toLowerCase() == 'active';
              
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          StatusBadge(status: user.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Finger ID: ${user.fingerId}'),
                      Text('PIN Enabled: ${user.pinEnabled ? "Yes" : "No"}'),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Edit'),
                            onPressed: () => _showEditUserDialog(context, dbService, user),
                          ),
                          if (user.status.toLowerCase() != 'pending')
                            TextButton.icon(
                              icon: Icon(
                                isActive ? Icons.block : Icons.check_circle,
                                size: 18,
                                color: isActive ? Colors.red : Colors.green,
                              ),
                              label: Text(
                                isActive ? 'Deactivate' : 'Activate',
                                style: TextStyle(
                                  color: isActive ? Colors.red : Colors.green,
                                ),
                              ),
                              onPressed: () {
                                final newStatus = isActive ? 'inactive' : 'active';
                                dbService.changeUserStatus(user.id, newStatus);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddUserDialog(context, dbService),
        icon: const Icon(Icons.person_add),
        label: const Text('ADD USER'),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context, DatabaseService db) {
    final nameController = TextEditingController();
    final fingerIdController = TextEditingController();
    bool pinEnabled = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: fingerIdController,
                      decoration: const InputDecoration(labelText: 'Finger ID (e.g. 1, 2)'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('PIN Enabled'),
                      value: pinEnabled,
                      onChanged: (val) {
                        setState(() => pinEnabled = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty || fingerIdController.text.trim().isEmpty) {
                      return;
                    }
                    final fingerId = int.tryParse(fingerIdController.text.trim()) ?? 0;
                    if (fingerId <= 0) return;

                    await db.addUser(
                      name: nameController.text.trim(),
                      fingerId: fingerId,
                      pinEnabled: pinEnabled,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditUserDialog(BuildContext context, DatabaseService db, AccessUser user) {
    final nameController = TextEditingController(text: user.name);
    bool pinEnabled = user.pinEnabled;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: TextEditingController(text: user.fingerId.toString()),
                      decoration: const InputDecoration(labelText: 'Finger ID (Cannot change)'),
                      readOnly: true,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('PIN Enabled'),
                      value: pinEnabled,
                      onChanged: (val) {
                        setState(() => pinEnabled = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) return;

                    await db.updateUser(
                      user.id,
                      name: nameController.text.trim(),
                      pinEnabled: pinEnabled,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
