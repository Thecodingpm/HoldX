/// Model for Future-Self Message
/// Stores text or audio message for urge intervention
class FutureSelfMessage {
  final String id;
  final String? textMessage;
  final String? audioFilePath;
  final DateTime createdAt;
  final DateTime? lastPlayedAt;

  FutureSelfMessage({
    required this.id,
    this.textMessage,
    this.audioFilePath,
    required this.createdAt,
    this.lastPlayedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'textMessage': textMessage,
      'audioFilePath': audioFilePath,
      'createdAt': createdAt.toIso8601String(),
      'lastPlayedAt': lastPlayedAt?.toIso8601String(),
    };
  }

  factory FutureSelfMessage.fromMap(Map<String, dynamic> map) {
    return FutureSelfMessage(
      id: map['id'] as String,
      textMessage: map['textMessage'] as String?,
      audioFilePath: map['audioFilePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastPlayedAt: map['lastPlayedAt'] != null
          ? DateTime.parse(map['lastPlayedAt'] as String)
          : null,
    );
  }

  FutureSelfMessage copyWith({
    String? id,
    String? textMessage,
    String? audioFilePath,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
  }) {
    return FutureSelfMessage(
      id: id ?? this.id,
      textMessage: textMessage ?? this.textMessage,
      audioFilePath: audioFilePath ?? this.audioFilePath,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }
}
