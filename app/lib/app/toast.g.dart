// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'toast.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App-wide unlock toasts ("✦ New character: …"), 2.4 s auto-dismiss.

@ProviderFor(ToastController)
final toastControllerProvider = ToastControllerProvider._();

/// App-wide unlock toasts ("✦ New character: …"), 2.4 s auto-dismiss.
final class ToastControllerProvider
    extends $NotifierProvider<ToastController, String?> {
  /// App-wide unlock toasts ("✦ New character: …"), 2.4 s auto-dismiss.
  ToastControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'toastControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toastControllerHash();

  @$internal
  @override
  ToastController create() => ToastController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$toastControllerHash() => r'fae00fe4b98e3b3edbb28c41f052360facfb86d5';

/// App-wide unlock toasts ("✦ New character: …"), 2.4 s auto-dismiss.

abstract class _$ToastController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
