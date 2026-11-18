import 'package:flutter/foundation.dart';

/// Persisted state tracking story turns and review prompt eligibility.
@immutable
class RatingPromptState {
  /// Lifetime successful story turns on this install.
  final int successfulTurns;

  /// Consecutive successful story turns since the last setback
  /// (error, paywall, story resting, rate limit, refund).
  final int cleanStreak;

  /// Timestamp of the last review attempt (successful or failed/unavailable).
  final DateTime? lastAttemptAt;

  /// How many times `requestReview()` has completed on this install (a try).
  /// An unavailable or thrown attempt uses the cooldown but is not counted.
  final int attempts;

  /// Whether `requestReview()` has ever been called on this install. Kept as
  /// a derived field so the stored JSON still reads for older builds.
  bool get requested => attempts >= 1;

  const RatingPromptState({
    this.successfulTurns = 0,
    this.cleanStreak = 0,
    this.lastAttemptAt,
    this.attempts = 0,
  });

  static const zero = RatingPromptState();

  RatingPromptState copyWith({
    int? successfulTurns,
    int? cleanStreak,
    DateTime? lastAttemptAt,
    int? attempts,
  }) {
    return RatingPromptState(
      successfulTurns: successfulTurns ?? this.successfulTurns,
      cleanStreak: cleanStreak ?? this.cleanStreak,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      attempts: attempts ?? this.attempts,
    );
  }

  Map<String, dynamic> toJson() => {
    'successful_turns': successfulTurns,
    'clean_streak': cleanStreak,
    'last_attempt_at': lastAttemptAt?.toIso8601String(),
    'attempts': attempts,
    'requested': requested,
  };

  factory RatingPromptState.fromJson(Map<String, dynamic> json) {
    final turns = json['successful_turns'];
    final streak = json['clean_streak'];
    final lastAttempt = json['last_attempt_at'];
    final req = json['requested'];
    final att = json['attempts'];

    int parsedTurns = 0;
    if (turns is num) {
      parsedTurns = turns.toInt();
    } else if (turns is String) {
      parsedTurns = int.tryParse(turns) ?? 0;
    }

    int parsedStreak = 0;
    if (streak is num) {
      parsedStreak = streak.toInt();
    } else if (streak is String) {
      parsedStreak = int.tryParse(streak) ?? 0;
    }

    DateTime? parsedAttempt;
    if (lastAttempt is String && lastAttempt.isNotEmpty) {
      parsedAttempt = DateTime.tryParse(lastAttempt);
    }

    bool parsedRequested = false;
    if (req is bool) {
      parsedRequested = req;
    } else if (req is String) {
      parsedRequested = req.toLowerCase() == 'true';
    }

    int parsedAttempts = 0;
    if (att is num) {
      parsedAttempts = att.toInt();
    } else if (att is String) {
      parsedAttempts = int.tryParse(att) ?? 0;
    }
    if (parsedAttempts < 0) parsedAttempts = 0;
    // Migration: asked once under the old rules counts as try 1.
    if (parsedAttempts == 0 && parsedRequested) parsedAttempts = 1;

    return RatingPromptState(
      successfulTurns: parsedTurns >= 0 ? parsedTurns : 0,
      cleanStreak: parsedStreak >= 0 ? parsedStreak : 0,
      lastAttemptAt: parsedAttempt,
      attempts: parsedAttempts,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RatingPromptState &&
          runtimeType == other.runtimeType &&
          successfulTurns == other.successfulTurns &&
          cleanStreak == other.cleanStreak &&
          lastAttemptAt == other.lastAttemptAt &&
          attempts == other.attempts;

  @override
  int get hashCode =>
      successfulTurns.hashCode ^
      cleanStreak.hashCode ^
      lastAttemptAt.hashCode ^
      attempts.hashCode;

  @override
  String toString() =>
      'RatingPromptState(successfulTurns: $successfulTurns, '
      'cleanStreak: $cleanStreak, '
      'lastAttemptAt: $lastAttemptAt, '
      'attempts: $attempts)';
}

/// The payoff moment that asks the policy for a review.
enum RatingTrigger {
  /// A new Lore Tome entry arrived for the player.
  lore,

  /// A scene picture the player asked for finished and is shown.
  picture,

  /// A voice line the player started played to the end.
  voice,

  /// Fallback: a successful turn once the install has [minTurnsForFallback].
  turns,
}

/// Pure policy governing when Google Play in-app review may be requested.
///
/// Rules:
/// - At least [minSuccessfulTurns] lifetime turns, and a clean streak of
///   [minCleanStreak] (no setback in the last three turns).
/// - The [RatingTrigger.turns] fallback also needs [minTurnsForFallback].
/// - Never in the first [quietPeriod] after the app was opened.
/// - At most [maxAttempts] tries per install, [retryCooldown] apart.
class RatingPromptPolicy {
  static const int minSuccessfulTurns = 6;
  static const int minTurnsForFallback = 10;
  static const int minCleanStreak = 3;
  static const int maxAttempts = 2;

  /// Minimum gap between tries (and after an unavailable/thrown attempt).
  static const Duration retryCooldown = Duration(days: 30);

  /// No ask this soon after the app was opened or came back to the front.
  static const Duration quietPeriod = Duration(minutes: 2);

  const RatingPromptPolicy();

  /// Returns the blocking reason if in-app review should not be requested,
  /// or null if eligible.
  String? blocker(
    RatingPromptState state,
    DateTime now, {
    required DateTime sessionStartedAt,
    required RatingTrigger trigger,
  }) {
    if (state.attempts >= maxAttempts) {
      return 'already tried ${state.attempts}/$maxAttempts times';
    }

    if (state.successfulTurns < minSuccessfulTurns) {
      return 'successful turns (${state.successfulTurns}/$minSuccessfulTurns) '
          'below threshold';
    }

    if (trigger == RatingTrigger.turns &&
        state.successfulTurns < minTurnsForFallback) {
      return 'successful turns (${state.successfulTurns}/'
          '$minTurnsForFallback) below the turn fallback';
    }

    // Never prompt right after a setback (error, refund, resting, or paywall).
    if (state.cleanStreak < minCleanStreak) {
      return 'clean streak (${state.cleanStreak}/$minCleanStreak) '
          'below threshold';
    }

    if (now.difference(sessionStartedAt) < quietPeriod) {
      return 'within the first ${quietPeriod.inMinutes} minutes of the app '
          'being opened';
    }

    if (state.lastAttemptAt != null) {
      final elapsed = now.difference(state.lastAttemptAt!);
      if (elapsed < retryCooldown) {
        return 'in cooldown since last attempt '
            '(${elapsed.inDays}/${retryCooldown.inDays} days)';
      }
    }

    return null;
  }
}
