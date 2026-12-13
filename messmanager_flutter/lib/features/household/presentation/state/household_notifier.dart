import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/utils/result.dart';
import '../../data/repositories/household_repository_impl.dart';
import '../../domain/entities/dispute_item.dart';
import '../../domain/entities/duty_item.dart';
import '../../domain/entities/household_notice.dart';
import 'household_state.dart';

part 'household_notifier.g.dart';

@riverpod
class HouseholdNotifier extends _$HouseholdNotifier {
  @override
  HouseholdState build() {
    Future<void>.microtask(load);
    return const HouseholdState(status: ViewStatus.loading);
  }

  String get _messId => ref.read(activeMessIdControllerProvider);

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final repo = ref.read(householdRepositoryProvider);
    final results = await Future.wait<dynamic>([
      repo.fetchNotices(messId: _messId),
      repo.fetchDuties(messId: _messId),
      repo.fetchMyDisputes(messId: _messId),
    ]);
    if (!ref.mounted) return;

    final notices = (results[0] as Result<List<HouseholdNotice>>).dataOrNull ?? const <HouseholdNotice>[];
    final duties = (results[1] as Result<List<DutyItem>>).dataOrNull ?? const <DutyItem>[];
    final disputes = (results[2] as Result<List<DisputeItem>>).dataOrNull ?? const <DisputeItem>[];

    state = state.copyWith(
      status: ViewStatus.success,
      notices: notices,
      duties: duties,
      disputes: disputes,
    );
  }

  Future<String?> createDispute({required String subject, required String description}) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await ref.read(householdRepositoryProvider).createDispute(
          messId: _messId,
          subject: subject,
          description: description,
        );
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmitting: false);
    return res.when(
      success: (_) {
        load();
        return null;
      },
      empty: (_) => null,
      error: (f) => ErrorMapper.localizationKey(f),
    );
  }
}
