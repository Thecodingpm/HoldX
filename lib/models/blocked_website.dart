class BlockedWebsite {
  final String id;
  final String domain;
  final bool includeSubdomains;
  final DateTime createdAt;
  final String? userNote; // Why user blocked this
  final bool isPremiumCategory;
  final bool enabled;

  BlockedWebsite({
    required this.id,
    required this.domain,
    this.includeSubdomains = true,
    required this.createdAt,
    this.userNote,
    this.isPremiumCategory = false,
    this.enabled = true,
  });

  factory BlockedWebsite.fromMap(Map<String, dynamic> map) {
    return BlockedWebsite(
      id: map['id'] as String,
      domain: map['domain'] as String,
      includeSubdomains: (map['include_subdomains'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      userNote: map['user_note'] as String?,
      isPremiumCategory: (map['is_premium_category'] as int) == 1,
      enabled: (map['enabled'] as int?) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'domain': domain,
      'include_subdomains': includeSubdomains ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'user_note': userNote,
      'is_premium_category': isPremiumCategory ? 1 : 0,
      'enabled': enabled ? 1 : 0,
    };
  }

  BlockedWebsite copyWith({
    String? id,
    String? domain,
    bool? includeSubdomains,
    DateTime? createdAt,
    String? userNote,
    bool? isPremiumCategory,
    bool? enabled,
  }) {
    return BlockedWebsite(
      id: id ?? this.id,
      domain: domain ?? this.domain,
      includeSubdomains: includeSubdomains ?? this.includeSubdomains,
      createdAt: createdAt ?? this.createdAt,
      userNote: userNote ?? this.userNote,
      isPremiumCategory: isPremiumCategory ?? this.isPremiumCategory,
      enabled: enabled ?? this.enabled,
    );
  }

  /// Check if a URL matches this blocked website
  bool matches(String url) {
    try {
      final uri = Uri.parse(url);
      final host = uri.host.toLowerCase();
      final blockedDomain = domain.toLowerCase();

      if (host == blockedDomain) {
        return true;
      }

      if (includeSubdomains) {
        // Check if host ends with .domain
        return host.endsWith('.$blockedDomain');
      }

      return false;
    } catch (e) {
      return false;
    }
  }
}
