import 'package:freezed_annotation/freezed_annotation.dart';

part 'shared_bazar_item.freezed.dart';
part 'shared_bazar_item.g.dart';

/// Sanitized shared view from `messes/{messId}/sharedBazarViews` (no private balances/receipts).
@freezed
abstract class SharedBazarItem with _$SharedBazarItem {
  const SharedBazarItem._();

  const factory SharedBazarItem({
    required String id,
    required String messId,
    required String summaryTitle,
    required int approvedTotalPoisha,
    required String purchaseDateIso,
    @Default('') String buyerDisplayName,
  }) = _SharedBazarItem;

  factory SharedBazarItem.fromJson(Map<String, dynamic> json) => _$SharedBazarItemFromJson(json);
}
