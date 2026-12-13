import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../data/repositories/auth_repository_impl.dart';
import 'auth_state.dart';

part 'auth_notifier.g.dart';

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() {
    Future<void>.microtask(restoreSession);
    return const AuthState();
  }

  Future<void> restoreSession() async {
    final messId = ref.read(activeMessIdControllerProvider);
    final result = await ref.read(authRepositoryProvider).getCurrentMembership(messId: messId);
    if (!ref.mounted) return;
    result.when(
      success: (member) => state = state.copyWith(status: ViewStatus.success, membership: member, errorKey: null),
      empty: (_) => state = state.copyWith(status: ViewStatus.empty, membership: null, errorKey: null),
      error: (failure) => state = state.copyWith(
        status: ViewStatus.error,
        errorKey: ErrorMapper.localizationKey(failure),
      ),
    );
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final messId = ref.read(activeMessIdControllerProvider);
    final result = await ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
          messId: messId,
        );
    if (!ref.mounted) return false;

    return result.when(
      success: (member) {
        state = state.copyWith(status: ViewStatus.success, membership: member, errorKey: null);
        return true;
      },
      empty: (_) {
        state = state.copyWith(status: ViewStatus.error, errorKey: 'errors.permission_denied');
        return false;
      },
      error: (failure) {
        state = state.copyWith(status: ViewStatus.error, errorKey: ErrorMapper.localizationKey(failure));
        return false;
      },
    );
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;
    state = const AuthState(status: ViewStatus.empty);
  }
}
