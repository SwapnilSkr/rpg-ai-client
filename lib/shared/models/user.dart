/// Player gender from onboarding; `null` when skipped (neutral avatar).
enum PlayerGender { male, female, nonBinary }

PlayerGender? playerGenderFromJson(String? raw) {
  return switch (raw) {
    'male' => PlayerGender.male,
    'female' => PlayerGender.female,
    'non_binary' => PlayerGender.nonBinary,
    _ => null,
  };
}

String? playerGenderToJson(PlayerGender? gender) {
  return switch (gender) {
    PlayerGender.male => 'male',
    PlayerGender.female => 'female',
    PlayerGender.nonBinary => 'non_binary',
    null => null,
  };
}

class UserPreferences {
  final bool nsfwEnabled;
  final String preferredModel;
  final String theme;
  final String narrationLength;
  final bool autoMemoryCuration;

  /// Display name chosen during post-auth onboarding.
  final String playerName;

  /// Optional gender from onboarding; unset when skipped.
  final PlayerGender? gender;

  /// Genre taste from onboarding (`narrative_style` keys); persisted on server.
  final List<String> interests;

  /// Guide arcs this account has already been shown, keyed by flow id. The
  /// account is the source of truth (see `GuideStore`); the device cache only
  /// keeps the first frame from waiting on the network.
  final Map<String, dynamic>? guideProgress;

  /// Player asked to be left alone by the guide, on any device.
  final bool guideOptOut;

  const UserPreferences({
    this.nsfwEnabled = false,
    this.preferredModel = 'gpt-4o',
    this.theme = 'dark',
    this.narrationLength = 'detailed',
    this.autoMemoryCuration = true,
    this.playerName = '',
    this.gender,
    this.interests = const [],
    this.guideProgress,
    this.guideOptOut = false,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final raw = json['interests'];
    final interests = raw is List
        ? raw.whereType<String>().toList()
        : const <String>[];
    return UserPreferences(
      nsfwEnabled: json['nsfw_enabled'] ?? false,
      preferredModel: json['preferred_model'] ?? 'gpt-4o',
      theme: json['theme'] ?? 'dark',
      narrationLength: json['narration_length'] ?? 'detailed',
      autoMemoryCuration: json['auto_memory_curation'] ?? true,
      playerName: (json['player_name'] as String?)?.trim() ?? '',
      gender: playerGenderFromJson(json['gender'] as String?),
      interests: interests,
      guideProgress: json['guide_progress'] is Map
          ? (json['guide_progress'] as Map).map(
              (key, value) => MapEntry(key.toString(), value),
            )
          : null,
      guideOptOut: json['guide_opt_out'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'nsfw_enabled': nsfwEnabled,
    'preferred_model': preferredModel,
    'theme': theme,
    'narration_length': narrationLength,
    'auto_memory_curation': autoMemoryCuration,
    if (playerName.isNotEmpty) 'player_name': playerName,
    if (gender != null) 'gender': playerGenderToJson(gender),
    if (interests.isNotEmpty) 'interests': interests,
    if (guideProgress != null) 'guide_progress': guideProgress,
    if (guideOptOut) 'guide_opt_out': guideOptOut,
  };
}

class User {
  final String id;
  final String email;
  final String? phone;
  final String username;
  final String tier;
  final UserPreferences preferences;
  final int? tokenBalance;
  final bool? canForge;
  final DateTime? ageConfirmedAt;

  /// Playing without an account. The server marks the session; a claim or
  /// merge hands back a user without it.
  final bool guest;

  /// Turns a guest has used of their allowance. Only meaningful when [guest].
  final int? guestTurns;

  /// Story languages the server offers, English first. Empty until the server
  /// sends them (an older cached user).
  final List<String> replyLanguages;

  const User({
    required this.id,
    required this.email,
    this.phone,
    required this.username,
    required this.tier,
    this.preferences = const UserPreferences(),
    this.tokenBalance,
    this.canForge,
    this.ageConfirmedAt,
    this.guest = false,
    this.guestTurns,
    this.replyLanguages = const [],
  });

  bool get canAccessForge =>
      canForge ?? (tier == 'premium' || tier == 'creator');

  User copyWith({
    String? id,
    String? email,
    String? phone,
    String? username,
    String? tier,
    UserPreferences? preferences,
    int? tokenBalance,
    bool? canForge,
    DateTime? ageConfirmedAt,
    bool? guest,
    int? guestTurns,
    List<String>? replyLanguages,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      username: username ?? this.username,
      tier: tier ?? this.tier,
      preferences: preferences ?? this.preferences,
      tokenBalance: tokenBalance ?? this.tokenBalance,
      canForge: canForge ?? this.canForge,
      ageConfirmedAt: ageConfirmedAt ?? this.ageConfirmedAt,
      guest: guest ?? this.guest,
      guestTurns: guestTurns ?? this.guestTurns,
      replyLanguages: replyLanguages ?? this.replyLanguages,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      username: json['username'] ?? '',
      tier: json['tier'] ?? 'free',
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(json['preferences'])
          : const UserPreferences(),
      tokenBalance: json['token_balance'],
      canForge: json['can_forge'] as bool?,
      ageConfirmedAt: json['age_confirmed_at'] != null
          ? DateTime.tryParse(json['age_confirmed_at'] as String)
          : null,
      guest: json['guest'] == true,
      guestTurns: json['guest_turns'] is int
          ? json['guest_turns'] as int
          : null,
      // The server sends `{code, label}` entries; a cached user saved by
      // [toJson] holds bare codes. Either way, keep the codes.
      replyLanguages: json['reply_languages'] is List
          ? [
              for (final e in json['reply_languages'] as List)
                if (e is String && e.isNotEmpty)
                  e
                else if (e is Map &&
                    e['code'] is String &&
                    (e['code'] as String).isNotEmpty)
                  e['code'] as String,
            ]
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'phone': phone,
    'username': username,
    'tier': tier,
    'preferences': preferences.toJson(),
    'token_balance': tokenBalance,
    if (canForge != null) 'can_forge': canForge,
    if (ageConfirmedAt != null)
      'age_confirmed_at': ageConfirmedAt!.toIso8601String(),
    if (guest) 'guest': true,
    if (guestTurns != null) 'guest_turns': guestTurns,
    if (replyLanguages.isNotEmpty) 'reply_languages': replyLanguages,
  };
}
