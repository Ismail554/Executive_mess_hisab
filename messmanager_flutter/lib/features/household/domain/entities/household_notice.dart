import 'package:freezed_annotation/freezed_annotation.dart';

part 'household_notice.freezed.dart';
part 'household_notice.g.dart';

/// Versioned household rule or notice from `messes/{messId}/notices`.
@freezed
abstract class HouseholdNotice with _$HouseholdNotice {
  const factory HouseholdNotice({
    required String id,
    required String messId,
    required String title,
    required String body,
    @Default(1) int version,
    DateTime? publishedAtUtc,
  }) = _HouseholdNotice;

  factory HouseholdNotice.fromJson(Map<String, dynamic> json) => _$HouseholdNoticeFromJson(json);
}
