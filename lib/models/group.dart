class Group {
  final String id;
  final String name;
  final String description;
  final String inviteCode;
  final String createdBy;
  final List<String> memberIds;
  final DateTime createdAt;

  const Group({
    required this.id,
    required this.name,
    required this.description,
    required this.inviteCode,
    required this.createdBy,
    required this.memberIds,
    required this.createdAt,
  });

  factory Group.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    DateTime createdAt;
    if (rawDate is DateTime) {
      createdAt = rawDate;
    } else if (rawDate is String) {
      createdAt = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    return Group(
      id: id,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      inviteCode: (map['inviteCode'] ?? '') as String,
      createdBy: (map['createdBy'] ?? '') as String,
      memberIds: List<String>.from(map['memberIds'] ?? const <String>[]),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'memberIds': memberIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
