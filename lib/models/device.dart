class Device {
  final String id;
  final String name;
  final String status;
  final int lastSeen;

  Device({
    required this.id,
    required this.name,
    required this.status,
    required this.lastSeen,
  });

  factory Device.fromMap(String id, Map<dynamic, dynamic> map) {
    return Device(
      id: id,
      name: map['name'] ?? '',
      status: map['status'] ?? '',
      lastSeen: map['lastSeen'] ?? 0,
    );
  }
}
