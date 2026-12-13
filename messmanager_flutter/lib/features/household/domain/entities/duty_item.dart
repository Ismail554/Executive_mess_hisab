import 'package:freezed_annotation/freezed_annotation.dart';

part 'duty_item.freezed.dart';
part 'duty_item.g.dart';

@freezed
abstract class DutyItem with _$DutyItem {
  const factory DutyItem({
    required String id,
    required String messId,
    required String title,
    required String assigneeName,
    @Default('') String scheduleLabel,
  }) = _DutyItem;

  factory DutyItem.fromJson(Map<String, dynamic> json) => _$DutyItemFromJson(json);
}
