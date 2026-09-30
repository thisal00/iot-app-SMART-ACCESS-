import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/app_profile.dart';
import 'home_screen.dart'; // The current Admin Home
import 'user_home_screen.dart'; // The new User Home

class RoleWrapper extends StatelessWidget {
  final User user;
  const RoleWrapper({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final dbService = context.read<DatabaseService>();

    return FutureBuilder<AppProfile>(
      future: dbService.getOrCreateAppProfile(user),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Error loading profile: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return const Scaffold(
            body: Center(child: Text('Profile not found')),
          );
        }

        // Pass the profile down via Provider for the nested screens to use
        return Provider<AppProfile>.value(
          value: profile,
          child: profile.role == 'admin'
              ? const HomeScreen() // Admin Dashboard
              : const UserHomeScreen(),
        );
      },
    );
  }
}
