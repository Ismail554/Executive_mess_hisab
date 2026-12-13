// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meals_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MealsNotifier)
final mealsProvider = MealsNotifierProvider._();

final class MealsNotifierProvider
    extends $NotifierProvider<MealsNotifier, MealsState> {
  MealsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mealsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mealsNotifierHash();

  @$internal
  @override
  MealsNotifier create() => MealsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MealsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MealsState>(value),
    );
  }
}

String _$mealsNotifierHash() => r'70dd7dc75b361cbccae425bc1c77f317180fa71e';

abstract class _$MealsNotifier extends $Notifier<MealsState> {
  MealsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MealsState, MealsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MealsState, MealsState>,
              MealsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
