import 'package:freezed_annotation/freezed_annotation.dart';

part 'dispute_item.freezed.dart';
part 'dispute_item.g.dart';

@freezed
abstract class DisputeItem with _$DisputeItem {
  const factory DisputeItem({
    required String id,
    required String messId,
    required String uid,
    required String subject,
    required String description,
    @Default('open') String status,
    DateTime? createdAtUtc,
  }) = _DisputeItem;

  factory DisputeItem.fromJson(Map<String, dynamic> json) => _$DisputeItemFromJson(json);
}
