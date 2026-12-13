import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/home_repository_impl.dart';
import 'home_state.dart';

part 'home_notifier.g.dart';

@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  HomeState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    Future<void>.microtask(load);
    return const HomeState(status: ViewStatus.loading);
  }

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    await _fetch();
  }

  Future<void> refresh() async {
    if (state.snapshot != null) {
      state = state.copyWith(status: ViewStatus.refreshing, errorKey: null);
    } else {
      state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    }
    await _fetch();
  }

  Future<void> retry() => load();

  Future<void> _fetch() async {
    final isConnected = await ref.read(connectivityServiceProvider).isConnected;
    final messId = ref.read(activeMessIdControllerProvider);
    final result = await ref.read(homeRepositoryProvider).fetchHomeSnapshot(messId: messId);
    if (!ref.mounted) return;

    result.when(
      success: (snapshot) => state = state.copyWith(
        status: ViewStatus.success,
        snapshot: snapshot,
        errorKey: null,
        isOffline: !isConnected,
      ),
      empty: (_) => state = state.copyWith(
        status: state.snapshot != null ? ViewStatus.success : ViewStatus.empty,
        errorKey: null,
        isOffline: !isConnected,
      ),
      error: (failure) => state = state.copyWith(
        status: state.snapshot != null ? ViewStatus.success : ViewStatus.error,
        errorKey: ErrorMapper.localizationKey(failure),
        isOffline: !isConnected,
      ),
    );
  }
}
