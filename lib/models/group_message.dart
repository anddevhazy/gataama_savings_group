class GroupMessage {
  final String id;
  final String groupId;
  final String? senderId;
  final String messageType;
  final String? content;
  final String? attachmentUrl;
  final String? attachmentType;
  final bool isPinned;
  final bool isEdited;
  final String? replyToId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? senderName;
  final String? senderAvatar;

  GroupMessage({
    required this.id,
    required this.groupId,
    this.senderId,
    required this.messageType,
    this.content,
    this.attachmentUrl,
    this.attachmentType,
    required this.isPinned,
    required this.isEdited,
    this.replyToId,
    required this.createdAt,
    required this.updatedAt,
    this.senderName,
    this.senderAvatar,
  });

  factory GroupMessage.fromJson(Map<String, dynamic> json) {
    return GroupMessage(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      senderId: json['sender_id'] as String?,
      messageType: json['message_type'] as String,
      content: json['content'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
      attachmentType: json['attachment_type'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      isEdited: json['is_edited'] as bool? ?? false,
      replyToId: json['reply_to_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      senderName: json['sender_name'] as String?,
      senderAvatar: json['sender_avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'sender_id': senderId,
      'message_type': messageType,
      'content': content,
      'attachment_url': attachmentUrl,
      'attachment_type': attachmentType,
      'is_pinned': isPinned,
      'is_edited': isEdited,
      'reply_to_id': replyToId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
