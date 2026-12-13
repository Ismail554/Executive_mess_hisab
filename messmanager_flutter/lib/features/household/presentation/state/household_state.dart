import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/dispute_item.dart';
import '../../domain/entities/duty_item.dart';
import '../../domain/entities/household_notice.dart';

part 'household_state.freezed.dart';

@freezed
abstract class HouseholdState with _$HouseholdState {
  const factory HouseholdState({
    @Default(ViewStatus.loading) ViewStatus status,
    @Default(<HouseholdNotice>[]) List<HouseholdNotice> notices,
    @Default(<DutyItem>[]) List<DutyItem> duties,
    @Default(<DisputeItem>[]) List<DisputeItem> disputes,
    @Default(false) bool isSubmitting,
    String? errorKey,
  }) = _HouseholdState;
}
