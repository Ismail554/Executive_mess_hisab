// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HouseholdNotifier)
final householdProvider = HouseholdNotifierProvider._();

final class HouseholdNotifierProvider
    extends $NotifierProvider<HouseholdNotifier, HouseholdState> {
  HouseholdNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdNotifierHash();

  @$internal
  @override
  HouseholdNotifier create() => HouseholdNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HouseholdState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HouseholdState>(value),
    );
  }
}

String _$householdNotifierHash() => r'adc376d696de1b994907d51d3c276c79f25dcfbc';

abstract class _$HouseholdNotifier extends $Notifier<HouseholdState> {
  HouseholdState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HouseholdState, HouseholdState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HouseholdState, HouseholdState>,
              HouseholdState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
