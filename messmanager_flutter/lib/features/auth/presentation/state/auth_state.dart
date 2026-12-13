import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/state/view_status.dart';
import '../../domain/entities/mess_membership.dart';

part 'auth_state.freezed.dart';

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    @Default(ViewStatus.initial) ViewStatus status,
    MessMembership? membership,
    String? errorKey,
  }) = _AuthState;

  bool get isAuthenticated => membership != null;
  bool get isSubmitting => status == ViewStatus.loading;
}
