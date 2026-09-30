class AccessUser {
  final String id;
  final String name;
  final int fingerId;
  final bool pinEnabled;
  final String status;

  AccessUser({
    required this.id,
    required this.name,
    required this.fingerId,
    required this.pinEnabled,
    required this.status,
  });

  factory AccessUser.fromMap(String id, Map<dynamic, dynamic> map) {
    return AccessUser(
      id: id,
      name: map['name'] ?? '',
      fingerId: map['fingerId'] ?? 0,
      pinEnabled: map['pinEnabled'] ?? false,
      status: map['status'] ?? '',
    );
  }
}
