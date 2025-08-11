class SearchResultEntity {
  final String type; // 'personal' atau 'group'
  final String id;
  final String name;
  final String? lastMessage;
  final String? lastMessageTime;
  final String? groupType; // Hanya untuk grup

  SearchResultEntity({
    required this.type,
    required this.id,
    required this.name,
    this.lastMessage,
    this.lastMessageTime,
    this.groupType,
  });

  // Factory constructor untuk membuat instance dari JSON
  factory SearchResultEntity.fromJson(Map<String, dynamic> json) {
    return SearchResultEntity(
      type: json['type'],
      // Backend mengirim 'conversationId' atau 'groupId', kita petakan ke satu field 'id'
      id: json['conversationId'] ?? json['groupId'],
      name: json['name'],
      lastMessage: json['lastMessage'],
      lastMessageTime: json['lastMessageTime'],
      groupType: json['groupType'],
    );
  }
}
