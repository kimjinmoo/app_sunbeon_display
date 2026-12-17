// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'display_permission_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(displayPermissionGateway)
final displayPermissionGatewayProvider = DisplayPermissionGatewayProvider._();

final class DisplayPermissionGatewayProvider
    extends
        $FunctionalProvider<
          DisplayPermissionGateway,
          DisplayPermissionGateway,
          DisplayPermissionGateway
        >
    with $Provider<DisplayPermissionGateway> {
  DisplayPermissionGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayPermissionGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayPermissionGatewayHash();

  @$internal
  @override
  $ProviderElement<DisplayPermissionGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DisplayPermissionGateway create(Ref ref) {
    return displayPermissionGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisplayPermissionGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisplayPermissionGateway>(value),
    );
  }
}

String _$displayPermissionGatewayHash() =>
    r'72b906581f2c52e20455f3f6baab49bf2385e0fb';
