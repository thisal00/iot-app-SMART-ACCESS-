import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/app_profile.dart';

class DatabaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  DatabaseReference get appProfilesRef => _db.ref('appProfiles');
  DatabaseReference get devicesRef => _db.ref('devices');
  DatabaseReference get usersRef => _db.ref('accessUsers');
  DatabaseReference get logsRef => _db.ref('accessLogs');
  DatabaseReference get enrollmentRequestsRef => _db.ref('enrollmentRequests');

  Stream<DatabaseEvent> get logsStream => logsRef.orderByChild('timestamp').onValue;
  Stream<DatabaseEvent> get usersStream => usersRef.onValue;
  Stream<DatabaseEvent> get deviceStream => devicesRef.child('DEVICE001').onValue;

  Future<AppProfile> getOrCreateAppProfile(User user) async {
    final ref = appProfilesRef.child(user.uid);
    final snapshot = await ref.get();

    if (snapshot.exists && snapshot.value != null) {
      return AppProfile.fromMap(
          user.uid, Map<dynamic, dynamic>.from(snapshot.value as Map));
    } else {
      final newProfile = {
        'name': user.displayName ?? 'Unknown',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'role': 'user', // Default role
        'status': 'active',
      };
      await ref.set(newProfile);
      return AppProfile.fromMap(user.uid, newProfile);
    }
  }

  Future<void> setDeviceStatus(
    String deviceId,
    String status,
  ) async {
    await devicesRef.child(deviceId).update({
      'status': status,
      'lastSeen': ServerValue.timestamp,
    });
  }

  Future<void> addAccessLog({
    required String deviceId,
    required String userName,
    required String method,
    required String status,
    required String userId,
    int? fingerId,
  }) async {
    final ref = logsRef.push();

    await ref.set({
      'deviceId': deviceId,
      'userId': userId,
      'userName': userName,
      'method': method,
      'status': status,
      'fingerId': fingerId,
      'timestamp': ServerValue.timestamp,
    });
  }

  Future<void> addUser({
    required String name,
    required int fingerId,
    required bool pinEnabled,
  }) async {
    final userRef = usersRef.push();
    final userId = userRef.key!;

    await userRef.set({
      'name': name,
      'fingerId': fingerId,
      'pinEnabled': pinEnabled,
      'status': 'pending',
    });

    final reqRef = enrollmentRequestsRef.push();
    await reqRef.set({
      'deviceId': 'DEVICE001',
      'userId': userId,
      'fingerId': fingerId,
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });
  }

  Future<void> updateUser(
    String userId, {
    required String name,
    required bool pinEnabled,
  }) async {
    await usersRef.child(userId).update({
      'name': name,
      'pinEnabled': pinEnabled,
    });
  }

  Future<void> changeUserStatus(String userId, String status) async {
    await usersRef.child(userId).update({
      'status': status,
    });
  }
}
