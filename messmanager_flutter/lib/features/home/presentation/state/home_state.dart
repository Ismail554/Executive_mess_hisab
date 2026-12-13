import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/member_home_snapshot.dart';

part 'home_state.freezed.dart';

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    @Default(ViewStatus.loading) ViewStatus status,
    MemberHomeSnapshot? snapshot,
    String? errorKey,
    @Default(false) bool isOffline,
  }) = _HomeState;
}
