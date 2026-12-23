// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(secureStore)
final secureStoreProvider = SecureStoreProvider._();

final class SecureStoreProvider
    extends $FunctionalProvider<SecureStore, SecureStore, SecureStore>
    with $Provider<SecureStore> {
  SecureStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'secureStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$secureStoreHash();

  @$internal
  @override
  $ProviderElement<SecureStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecureStore create(Ref ref) {
    return secureStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecureStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecureStore>(value),
    );
  }
}

String _$secureStoreHash() => r'4152faa8e5b4f3e77b4fbdc5fc1bb48f80b1a2d0';

/// Tokens loaded at bootstrap (ProviderScope override in main.dart);
/// null means "nothing stored".

@ProviderFor(initialTokens)
final initialTokensProvider = InitialTokensProvider._();

/// Tokens loaded at bootstrap (ProviderScope override in main.dart);
/// null means "nothing stored".

final class InitialTokensProvider
    extends $FunctionalProvider<AuthTokens?, AuthTokens?, AuthTokens?>
    with $Provider<AuthTokens?> {
  /// Tokens loaded at bootstrap (ProviderScope override in main.dart);
  /// null means "nothing stored".
  InitialTokensProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialTokensProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialTokensHash();

  @$internal
  @override
  $ProviderElement<AuthTokens?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthTokens? create(Ref ref) {
    return initialTokens(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthTokens? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthTokens?>(value),
    );
  }
}

String _$initialTokensHash() => r'8052e01c70fc4fadff60a011f1380ed560c18207';

/// In-memory token state, mirrored to secure storage on every change.
/// All ABS requests read the access token from here.

@ProviderFor(TokenController)
final tokenControllerProvider = TokenControllerProvider._();

/// In-memory token state, mirrored to secure storage on every change.
/// All ABS requests read the access token from here.
final class TokenControllerProvider
    extends $NotifierProvider<TokenController, AuthTokens?> {
  /// In-memory token state, mirrored to secure storage on every change.
  /// All ABS requests read the access token from here.
  TokenControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tokenControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tokenControllerHash();

  @$internal
  @override
  TokenController create() => TokenController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthTokens? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthTokens?>(value),
    );
  }
}

String _$tokenControllerHash() => r'd341ae14a9c982f02c8d15fbebe5438f70fedfee';

/// In-memory token state, mirrored to secure storage on every change.
/// All ABS requests read the access token from here.

abstract class _$TokenController extends $Notifier<AuthTokens?> {
  AuthTokens? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthTokens?, AuthTokens?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthTokens?, AuthTokens?>,
              AuthTokens?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
