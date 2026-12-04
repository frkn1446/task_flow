import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';
import 'package:task_flow/core/ids/ids.dart';

/// A reward of the shop.
class Reward {
  const new({
    required this.id,
    required this.title,
    required this.cost,
    this.emoji,
    this.active = true,
  });

  final String id;
  final String title;
  final String? emoji;
  final int cost;
  final bool active;
}

/// Points, rewards and badges (ROADMAP 3.5.1, 3.5.5). Deleting is soft.
class GamificationRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$PointsLedgerTable, PointsLedgerRow> _liveLedger() =>
      _db.select(_db.pointsLedger)..where((t) => t.deletedAt.isNull());

  LedgerLine _line(PointsLedgerRow r) => LedgerLine(
    reason: r.reason,
    refType: r.refType,
    refId: r.refId,
    points: r.points,
  );

  Future<List<LedgerLine>> ledger() async => [
    for (final r in await _liveLedger().get()) _line(r),
  ];

  /// The live ledger lines, live.
  Stream<List<LedgerLine>> watchLedger() =>
      _liveLedger().watch().map((rows) => [for (final r in rows) _line(r)]);

  /// Writes [add] on [date] and takes back the lines named by [revoke]
  /// (keys of [LedgerLine.key]).
  Future<void> apply({
    required LogicalDate date,
    required List<LedgerLine> add,
    required List<String> revoke,
  }) async {
    if (add.isEmpty && revoke.isEmpty) return;
    final now = _nowMs;
    final device = await _deviceId();
    await _db.transaction(() async {
      for (final l in add) {
        await _db
            .into(_db.pointsLedger)
            .insert(
              PointsLedgerCompanion.insert(
                id: _ids.newId(),
                createdAt: now,
                updatedAt: now,
                deviceId: device,
                date: date.toIso(),
                points: l.points,
                reason: l.reason,
                refType: l.refType,
                refId: l.refId,
              ),
            );
      }
      if (revoke.isEmpty) return;
      final rows = await _liveLedger().get();
      for (final r in rows) {
        if (!revoke.contains(_line(r).key)) continue;
        await (_db.update(
          _db.pointsLedger,
        )..where((t) => t.id.equals(r.id))).write(
          PointsLedgerCompanion(
            updatedAt: Value(now),
            deviceId: Value(device),
            deletedAt: Value(now),
          ),
        );
      }
    });
  }

  // Rewards ------------------------------------------------------------

  Reward _reward(RewardRow r) => Reward(
    id: r.id,
    title: r.title,
    emoji: r.emoji,
    cost: r.cost,
    active: r.active,
  );

  Stream<List<Reward>> watchRewards() =>
      (_db.select(_db.rewards)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch()
          .map((rows) => [for (final r in rows) _reward(r)]);

  Future<List<Reward>> rewards() async => [
    for (final r
        in await (_db.select(_db.rewards)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get())
      _reward(r),
  ];

  Future<Reward> addReward({
    required String title,
    required int cost,
    String? emoji,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title', 'blank');
    if (cost <= 0) throw ArgumentError.value(cost, 'cost', 'must be positive');
    final id = _ids.newId();
    final now = _nowMs;
    await _db
        .into(_db.rewards)
        .insert(
          RewardsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            title: trimmed,
            cost: cost,
            emoji: Value(emoji == null || emoji.trim().isEmpty ? null : emoji),
          ),
        );
    return Reward(id: id, title: trimmed, cost: cost, emoji: emoji);
  }

  Future<void> removeReward(String id) async {
    await (_db.update(_db.rewards)..where((t) => t.id.equals(id))).write(
      RewardsCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  /// Buys [reward] with points; returns `false` when the balance is short.
  Future<bool> redeem(Reward reward, LogicalDate date) async {
    if (balance(await ledger()) < reward.cost) return false;
    await apply(
      date: date,
      add: [
        LedgerLine(
          reason: 'reward_redeem',
          refType: 'reward',
          refId: '${reward.id}:${_ids.newId()}',
          points: -reward.cost,
        ),
      ],
      revoke: const [],
    );
    return true;
  }

  // Badges -------------------------------------------------------------

  Stream<Set<String>> watchBadges() =>
      (_db.select(_db.badges)..where((t) => t.deletedAt.isNull())).watch().map(
        (rows) => {for (final r in rows) r.code},
      );

  Future<Set<String>> badges() async => {
    for (final r in await (_db.select(
      _db.badges,
    )..where((t) => t.deletedAt.isNull())).get())
      r.code,
  };

  /// Records the badges not earned yet; returns the new ones.
  Future<Set<String>> grant(Set<BadgeCode> earned) async {
    final have = await badges();
    final fresh = {
      for (final b in earned)
        if (!have.contains(b.code)) b.code,
    };
    final now = _nowMs;
    final device = await _deviceId();
    for (final code in fresh) {
      await _db
          .into(_db.badges)
          .insert(
            BadgesCompanion.insert(
              id: _ids.newId(),
              createdAt: now,
              updatedAt: now,
              deviceId: device,
              code: code,
              earnedAt: now,
            ),
          );
    }
    return fresh;
  }
}
