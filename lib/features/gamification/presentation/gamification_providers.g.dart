// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the game is kept in step with the data (real runs only).

@ProviderFor(gameSyncEnabled)
final gameSyncEnabledProvider = GameSyncEnabledProvider._();

/// Whether the game is kept in step with the data (real runs only).

final class GameSyncEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the game is kept in step with the data (real runs only).
  GameSyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameSyncEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameSyncEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return gameSyncEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$gameSyncEnabledHash() => r'0b43941f4df19b9ecd5b9339c64d2476f3d4e525';

@ProviderFor(gamificationRepository)
final gamificationRepositoryProvider = GamificationRepositoryProvider._();

final class GamificationRepositoryProvider
    extends
        $FunctionalProvider<
          GamificationRepository,
          GamificationRepository,
          GamificationRepository
        >
    with $Provider<GamificationRepository> {
  GamificationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gamificationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gamificationRepositoryHash();

  @$internal
  @override
  $ProviderElement<GamificationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GamificationRepository create(Ref ref) {
    return gamificationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GamificationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GamificationRepository>(value),
    );
  }
}

String _$gamificationRepositoryHash() =>
    r'7eb22d3731ed30ee0f9068a21b80035153196ffc';

/// The chosen level of the game.

@ProviderFor(gamificationLevel)
final gamificationLevelProvider = GamificationLevelProvider._();

/// The chosen level of the game.

final class GamificationLevelProvider
    extends
        $FunctionalProvider<
          GamificationLevel,
          GamificationLevel,
          GamificationLevel
        >
    with $Provider<GamificationLevel> {
  /// The chosen level of the game.
  GamificationLevelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gamificationLevelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gamificationLevelHash();

  @$internal
  @override
  $ProviderElement<GamificationLevel> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GamificationLevel create(Ref ref) {
    return gamificationLevel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GamificationLevel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GamificationLevel>(value),
    );
  }
}

String _$gamificationLevelHash() => r'b568167758278536abb7337ad9c6206a281f761e';

@ProviderFor(ledgerLines)
final ledgerLinesProvider = LedgerLinesProvider._();

final class LedgerLinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LedgerLine>>,
          List<LedgerLine>,
          Stream<List<LedgerLine>>
        >
    with $FutureModifier<List<LedgerLine>>, $StreamProvider<List<LedgerLine>> {
  LedgerLinesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ledgerLinesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ledgerLinesHash();

  @$internal
  @override
  $StreamProviderElement<List<LedgerLine>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LedgerLine>> create(Ref ref) {
    return ledgerLines(ref);
  }
}

String _$ledgerLinesHash() => r'e2a9ba6367abe1b0b7a66be558fc4fcc05d9846b';

@ProviderFor(earnedBadgeCodes)
final earnedBadgeCodesProvider = EarnedBadgeCodesProvider._();

final class EarnedBadgeCodesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  EarnedBadgeCodesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'earnedBadgeCodesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$earnedBadgeCodesHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return earnedBadgeCodes(ref);
  }
}

String _$earnedBadgeCodesHash() => r'101da18922714abeee312e36778e67f299b04c04';

@ProviderFor(rewards)
final rewardsProvider = RewardsProvider._();

final class RewardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Reward>>,
          List<Reward>,
          Stream<List<Reward>>
        >
    with $FutureModifier<List<Reward>>, $StreamProvider<List<Reward>> {
  RewardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rewardsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rewardsHash();

  @$internal
  @override
  $StreamProviderElement<List<Reward>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Reward>> create(Ref ref) {
    return rewards(ref);
  }
}

String _$rewardsHash() => r'db38f776f9aab928c0f14c8582d5dd3b6b1e3cc8';

/// The points balance (XP is the same number: the ledger total).

@ProviderFor(pointsBalance)
final pointsBalanceProvider = PointsBalanceProvider._();

/// The points balance (XP is the same number: the ledger total).

final class PointsBalanceProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The points balance (XP is the same number: the ledger total).
  PointsBalanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pointsBalanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pointsBalanceHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return pointsBalance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$pointsBalanceHash() => r'534e9b480aeb767c7ab800b16c68805543db7ef2';

/// XP = what was earned, never what was spent.

@ProviderFor(totalXp)
final totalXpProvider = TotalXpProvider._();

/// XP = what was earned, never what was spent.

final class TotalXpProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// XP = what was earned, never what was spent.
  TotalXpProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalXpProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalXpHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return totalXp(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$totalXpHash() => r'7b83fbc6f5cf7ff1d91549a4173e65ab629b9f4e';

/// Whether every stored source of [entitledLedger] and [badgeFacts] has
/// loaded. Until then they are built from empty lists, and a reconciliation
/// would take back every line only to write it again a moment later, with
/// today's date (DNT-33).

@ProviderFor(gameInputsReady)
final gameInputsReadyProvider = GameInputsReadyProvider._();

/// Whether every stored source of [entitledLedger] and [badgeFacts] has
/// loaded. Until then they are built from empty lists, and a reconciliation
/// would take back every line only to write it again a moment later, with
/// today's date (DNT-33).

final class GameInputsReadyProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether every stored source of [entitledLedger] and [badgeFacts] has
  /// loaded. Until then they are built from empty lists, and a reconciliation
  /// would take back every line only to write it again a moment later, with
  /// today's date (DNT-33).
  GameInputsReadyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameInputsReadyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameInputsReadyHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return gameInputsReady(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$gameInputsReadyHash() => r'8d38c9d28df1b55a7e6db296e9c9bd4dff731212';

/// The points the data entitles the user to right now.

@ProviderFor(entitledLedger)
final entitledLedgerProvider = EntitledLedgerProvider._();

/// The points the data entitles the user to right now.

final class EntitledLedgerProvider
    extends
        $FunctionalProvider<
          List<LedgerLine>,
          List<LedgerLine>,
          List<LedgerLine>
        >
    with $Provider<List<LedgerLine>> {
  /// The points the data entitles the user to right now.
  EntitledLedgerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entitledLedgerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entitledLedgerHash();

  @$internal
  @override
  $ProviderElement<List<LedgerLine>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<LedgerLine> create(Ref ref) {
    return entitledLedger(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LedgerLine> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LedgerLine>>(value),
    );
  }
}

String _$entitledLedgerHash() => r'abf50c6be07169e6a65190099ca86c98158b2dd6';

/// The facts the badges look at.

@ProviderFor(badgeFacts)
final badgeFactsProvider = BadgeFactsProvider._();

/// The facts the badges look at.

final class BadgeFactsProvider
    extends $FunctionalProvider<BadgeFacts, BadgeFacts, BadgeFacts>
    with $Provider<BadgeFacts> {
  /// The facts the badges look at.
  BadgeFactsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'badgeFactsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$badgeFactsHash();

  @$internal
  @override
  $ProviderElement<BadgeFacts> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BadgeFacts create(Ref ref) {
    return badgeFacts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BadgeFacts value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BadgeFacts>(value),
    );
  }
}

String _$badgeFactsHash() => r'887124f0a767abaa7a62943491e2b969a8e6f970';
