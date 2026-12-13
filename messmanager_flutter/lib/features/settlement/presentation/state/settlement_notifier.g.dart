// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SettlementNotifier)
final settlementProvider = SettlementNotifierProvider._();

final class SettlementNotifierProvider
    extends $NotifierProvider<SettlementNotifier, SettlementState> {
  SettlementNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settlementProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settlementNotifierHash();

  @$internal
  @override
  SettlementNotifier create() => SettlementNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettlementState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettlementState>(value),
    );
  }
}

String _$settlementNotifierHash() =>
    r'aba2630f4105f189d1b9828626ade299f2648d49';

abstract class _$SettlementNotifier extends $Notifier<SettlementState> {
  SettlementState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SettlementState, SettlementState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SettlementState, SettlementState>,
              SettlementState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
