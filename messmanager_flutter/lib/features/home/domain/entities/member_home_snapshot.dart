import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'member_home_snapshot.freezed.dart';
part 'member_home_snapshot.g.dart';

/// Server-computed member home projection from `messes/{messId}/memberViews/{uid}`.
@freezed
abstract class MemberHomeSnapshot with _$MemberHomeSnapshot {
  const MemberHomeSnapshot._();

  const factory MemberHomeSnapshot({
    required String messId,
    required String cycleId,
    @Default(CycleStatus.open) CycleStatus cycleStatus,
    @Default(0) int postedMealBalancePoisha,
    @Default(0) int estimatedMealLiabilityPoisha,
    @Default(0) int estimatedAvailableMealPoisha,
    @Default(0) int suggestedTopUpPoisha,
    @Default(0) int housingDuePoisha,
    @Default(0) int provisionalMealRatePoisha,
    DateTime? nextMealCutoffUtc,
  }) = _MemberHomeSnapshot;

  factory MemberHomeSnapshot.fromJson(Map<String, dynamic> json) => _$MemberHomeSnapshotFromJson(json);
}
