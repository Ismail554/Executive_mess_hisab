import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'financial_alert.freezed.dart';
part 'financial_alert.g.dart';

/// Persistent V4 financial mismatch or reconciliation alert (`financialAlerts/{alertId}`).
@freezed
abstract class FinancialAlert with _$FinancialAlert {
  const FinancialAlert._();

  const factory FinancialAlert({
    required String id,
    required String messId,
    required FinancialAlertKind kind,
    required int deltaPoisha,
    @Default(false) bool isAcknowledged,
    DateTime? createdAtUtc,
  }) = _FinancialAlert;

  factory FinancialAlert.fromJson(Map<String, dynamic> json) => _$FinancialAlertFromJson(json);
}
