// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manager_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ManagerNotifier)
final managerProvider = ManagerNotifierProvider._();

final class ManagerNotifierProvider
    extends $NotifierProvider<ManagerNotifier, ManagerState> {
  ManagerNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'managerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$managerNotifierHash();

  @$internal
  @override
  ManagerNotifier create() => ManagerNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ManagerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ManagerState>(value),
    );
  }
}

String _$managerNotifierHash() => r'7f7f3729ae2bc7a76337ab3b9e8ef465503d0513';

abstract class _$ManagerNotifier extends $Notifier<ManagerState> {
  ManagerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ManagerState, ManagerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ManagerState, ManagerState>,
              ManagerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
