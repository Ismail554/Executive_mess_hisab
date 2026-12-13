import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/member_bill.dart';

part 'bills_state.freezed.dart';

@freezed
abstract class BillsState with _$BillsState {
  const factory BillsState({
    @Default(ViewStatus.loading) ViewStatus status,
    @Default(<MemberBill>[]) List<MemberBill> bills,
    @Default(false) bool isSubmitting,
    String? errorKey,
  }) = _BillsState;
}
