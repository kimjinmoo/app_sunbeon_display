// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'display_board_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(displayTransportGateway)
final displayTransportGatewayProvider = DisplayTransportGatewayProvider._();

final class DisplayTransportGatewayProvider
    extends
        $FunctionalProvider<
          DisplayTransportGateway,
          DisplayTransportGateway,
          DisplayTransportGateway
        >
    with $Provider<DisplayTransportGateway> {
  DisplayTransportGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayTransportGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayTransportGatewayHash();

  @$internal
  @override
  $ProviderElement<DisplayTransportGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DisplayTransportGateway create(Ref ref) {
    return displayTransportGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisplayTransportGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisplayTransportGateway>(value),
    );
  }
}

String _$displayTransportGatewayHash() =>
    r'43818308ebaa66e73144e436d728c883541be07a';

@ProviderFor(displaySnapshotCache)
final displaySnapshotCacheProvider = DisplaySnapshotCacheProvider._();

final class DisplaySnapshotCacheProvider
    extends
        $FunctionalProvider<
          DisplaySnapshotCache,
          DisplaySnapshotCache,
          DisplaySnapshotCache
        >
    with $Provider<DisplaySnapshotCache> {
  DisplaySnapshotCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displaySnapshotCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displaySnapshotCacheHash();

  @$internal
  @override
  $ProviderElement<DisplaySnapshotCache> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DisplaySnapshotCache create(Ref ref) {
    return displaySnapshotCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisplaySnapshotCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisplaySnapshotCache>(value),
    );
  }
}

String _$displaySnapshotCacheHash() =>
    r'54b46df442ff5509dec2eff7ab9f19bde1035d6e';

@ProviderFor(DisplayBoardViewModel)
final displayBoardViewModelProvider = DisplayBoardViewModelProvider._();

final class DisplayBoardViewModelProvider
    extends $NotifierProvider<DisplayBoardViewModel, DisplayBoardUiState> {
  DisplayBoardViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayBoardViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayBoardViewModelHash();

  @$internal
  @override
  DisplayBoardViewModel create() => DisplayBoardViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisplayBoardUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisplayBoardUiState>(value),
    );
  }
}

String _$displayBoardViewModelHash() =>
    r'dd750a46bd78a1b1b6e129e9e397a1a935b017bd';

abstract class _$DisplayBoardViewModel extends $Notifier<DisplayBoardUiState> {
  DisplayBoardUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DisplayBoardUiState, DisplayBoardUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DisplayBoardUiState, DisplayBoardUiState>,
              DisplayBoardUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
