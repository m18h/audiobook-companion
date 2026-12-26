// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'companion_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null when connected straight to ABS — books then process on this device.
/// Shares [absDio] so both APIs refresh tokens through one single flight.

@ProviderFor(companionApi)
final companionApiProvider = CompanionApiProvider._();

/// Null when connected straight to ABS — books then process on this device.
/// Shares [absDio] so both APIs refresh tokens through one single flight.

final class CompanionApiProvider
    extends $FunctionalProvider<CompanionApi?, CompanionApi?, CompanionApi?>
    with $Provider<CompanionApi?> {
  /// Null when connected straight to ABS — books then process on this device.
  /// Shares [absDio] so both APIs refresh tokens through one single flight.
  CompanionApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'companionApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$companionApiHash();

  @$internal
  @override
  $ProviderElement<CompanionApi?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CompanionApi? create(Ref ref) {
    return companionApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompanionApi? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompanionApi?>(value),
    );
  }
}

String _$companionApiHash() => r'95cb2fb9d386f945f8e09d5a179b8d6682b189c6';
