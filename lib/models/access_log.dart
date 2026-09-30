class AccessLog {
  final String id;
  final String deviceId;
  final String userId;
  final String userName;
  final String method;
  final int? fingerId;
  final String status;
  final int timestamp;

  AccessLog({
    required this.id,
    required this.deviceId,
    required this.userId,
    required this.userName,
    required this.method,
    this.fingerId,
    required this.status,
    required this.timestamp,
  });

  factory AccessLog.fromMap(String id, Map<dynamic, dynamic> map) {
    return AccessLog(
      id: id,
      deviceId: map['deviceId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      method: map['method'] ?? '',
      fingerId: map['fingerId'],
      status: map['status'] ?? '',
      timestamp: map['timestamp'] ?? 0,
    );
  }
}
